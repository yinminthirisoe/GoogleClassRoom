package com.spring.repository;

import com.spring.model.User;
import java.util.List;

public interface UserRepository {
    void save(User user);
    void update(User user);
    User findById(int id);
    User findByEmail(String email);
    List<User> findAll();
    List<User> findActiveByDefaultRole(User.DefaultRole role);
    void delete(int id);
    boolean existsByEmail(String email);
}
