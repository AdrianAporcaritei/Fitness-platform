package com.anafitlab.backend.common.validation;

import java.lang.annotation.Documented;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

import jakarta.validation.Constraint;
import jakarta.validation.Payload;

import static java.lang.annotation.ElementType.TYPE;

/** An exercise's secondary muscle groups hold no duplicates and not the primary group. */
@Documented
@Constraint(validatedBy = SecondaryMusclesValidator.class)
@Target({ TYPE })
@Retention(RetentionPolicy.RUNTIME)
public @interface ValidSecondaryMuscles {

	String message() default "INVALID";

	Class<?>[] groups() default {};

	Class<? extends Payload>[] payload() default {};

}
