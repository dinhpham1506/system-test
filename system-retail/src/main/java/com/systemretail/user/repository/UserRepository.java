package com.systemretail.user.repository;

import com.systemretail.user.entity.User;
import com.systemretail.user.enums.Status;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;
import java.util.List;

public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByEmail(String email);


    boolean existsByEmail(String email);
    List<User> findByStatus(Status status);
}