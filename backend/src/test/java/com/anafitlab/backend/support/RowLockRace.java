package com.anafitlab.backend.support;

import static org.assertj.core.api.Assertions.fail;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.util.ArrayList;
import java.util.List;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.TimeUnit;

import javax.sql.DataSource;

import org.springframework.jdbc.core.JdbcTemplate;

/**
 * Reproduces a write race deterministically: a separate transaction locks a row, the contender starts and must
 * block on that lock, then the locking transaction applies a concurrent change and commits.
 */
public final class RowLockRace {

	private RowLockRace() {
	}

	/**
	 * @param lockSql SELECT ... FOR UPDATE taking the row lock
	 * @param concurrentChangeSql the change committed while the contender waits
	 * @return what the contender threw, or null if it succeeded
	 */
	public static Throwable run(DataSource dataSource, String lockSql, String concurrentChangeSql, Object id,
			Runnable contender) throws Exception {
		JdbcTemplate monitor = new JdbcTemplate(dataSource);
		ExecutorService pool = Executors.newSingleThreadExecutor();
		try (Connection holder = dataSource.getConnection()) {
			holder.setAutoCommit(false);
			execute(holder, lockSql, id);
			Future<?> result = pool.submit(contender);
			awaitBlockedOnLock(monitor, result);
			execute(holder, concurrentChangeSql, id);
			holder.commit();
			try {
				result.get(30, TimeUnit.SECONDS);
				return null;
			}
			catch (ExecutionException e) {
				return e.getCause();
			}
		}
		finally {
			pool.shutdownNow();
		}
	}

	/**
	 * Runs several contenders at once behind a row lock: all of them must block on it, then the lock is released
	 * (nothing changed) so they proceed concurrently.
	 * @return what each contender threw, in order (null for one that succeeded)
	 */
	public static List<Throwable> runAll(DataSource dataSource, String lockSql, Object id, Runnable... contenders)
			throws Exception {
		JdbcTemplate monitor = new JdbcTemplate(dataSource);
		ExecutorService pool = Executors.newFixedThreadPool(contenders.length);
		try (Connection holder = dataSource.getConnection()) {
			holder.setAutoCommit(false);
			execute(holder, lockSql, id);
			List<Future<?>> results = new ArrayList<>();
			for (Runnable contender : contenders) {
				results.add(pool.submit(contender));
			}
			awaitBlockedOnLock(monitor, results);
			holder.commit();
			List<Throwable> outcomes = new ArrayList<>();
			for (Future<?> result : results) {
				try {
					result.get(30, TimeUnit.SECONDS);
					outcomes.add(null);
				}
				catch (ExecutionException e) {
					outcomes.add(e.getCause());
				}
			}
			return outcomes;
		}
		finally {
			pool.shutdownNow();
		}
	}

	/**
	 * Runs two contenders behind a row lock: {@code second} starts once {@code first} waits for a lock, and the row
	 * is released (nothing changed) once both wait. {@code first} then gets the row before {@code second}.
	 * @return what each contender threw, in order (null for one that succeeded)
	 */
	public static List<Throwable> runInOrder(DataSource dataSource, String lockSql, Object id, Runnable first,
			Runnable second) throws Exception {
		JdbcTemplate monitor = new JdbcTemplate(dataSource);
		return runAll(dataSource, lockSql, id, first, () -> {
			long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(10);
			while (waitingForALock(monitor) == 0) {
				if (System.nanoTime() > deadline) {
					throw new IllegalStateException("the first contender never waited for the lock");
				}
				Thread.onSpinWait();
			}
			second.run();
		});
	}

	private static int waitingForALock(JdbcTemplate monitor) {
		return monitor.queryForObject(
				"SELECT count(*) FROM pg_stat_activity WHERE datname = current_database() AND wait_event_type = 'Lock'",
				Integer.class);
	}

	private static void execute(Connection connection, String sql, Object id) throws Exception {
		try (PreparedStatement statement = connection.prepareStatement(sql)) {
			statement.setObject(1, id);
			statement.execute();
		}
	}

	private static void awaitBlockedOnLock(JdbcTemplate monitor, Future<?> contender) throws Exception {
		awaitBlockedOnLock(monitor, List.of(contender));
	}

	private static void awaitBlockedOnLock(JdbcTemplate monitor, List<Future<?>> contenders) throws Exception {
		long deadline = System.nanoTime() + TimeUnit.SECONDS.toNanos(10);
		while (System.nanoTime() < deadline) {
			if (waitingForALock(monitor) >= contenders.size()) {
				return;
			}
			if (contenders.stream().anyMatch(Future::isDone)) {
				fail("contender finished without waiting for the row lock");
			}
			Thread.sleep(20);
		}
		fail("contender never blocked on the row lock");
	}

}
