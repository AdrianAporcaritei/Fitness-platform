package com.anafitlab.backend.profile.repository;

import java.util.UUID;

import org.springframework.data.jpa.repository.JpaRepository;

import com.anafitlab.backend.profile.entity.ClientProfile;

public interface ClientProfileRepository extends JpaRepository<ClientProfile, UUID> {

}
