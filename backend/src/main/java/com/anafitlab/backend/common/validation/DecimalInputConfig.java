package com.anafitlab.backend.common.validation;

import java.math.BigDecimal;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

import tools.jackson.databind.JacksonModule;
import tools.jackson.databind.module.SimpleModule;

/** Registers {@link BoundedBigDecimalDeserializer} for every {@code BigDecimal} in request bodies. */
@Configuration(proxyBeanMethods = false)
class DecimalInputConfig {

	@Bean
	JacksonModule boundedDecimalModule() {
		return new SimpleModule("bounded-decimals").addDeserializer(BigDecimal.class,
				new BoundedBigDecimalDeserializer());
	}

}
