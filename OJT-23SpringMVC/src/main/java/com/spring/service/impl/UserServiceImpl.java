package com.spring.service.impl;

import com.spring.dto.UserDto;
import com.spring.mapper.UserMapper;
import com.spring.model.User;
import com.spring.repository.UserRepository;
import com.spring.service.UserService;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Date;
import java.util.List;

@Service
@Transactional
public class UserServiceImpl implements UserService {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private BCryptPasswordEncoder passwordEncoder;

    @Override
    @Transactional
    public void register(UserDto userDto) {
        User user = userMapper.toEntity(userDto);
        // Hash the password with BCrypt before persisting
        user.setPassword(passwordEncoder.encode(userDto.getPassword()));
        user.setActive(true);
        user.setCreatedAt(new Date());
        user.setUpdatedAt(new Date());
        userRepository.save(user);
    }

    @Override
    @Transactional(readOnly = true)
    public UserDto login(String email, String password) {
        User user = userRepository.findByEmail(email);
        if (user == null || !user.isActive()) return null;

        // Support both plain-text (legacy sample data) and BCrypt hashed passwords
        boolean matches;
        String stored = user.getPassword();
        if (stored != null && stored.startsWith("$2")) {
            // BCrypt hash
            matches = passwordEncoder.matches(password, stored);
        } else {
            // Plain text (backward-compatible for existing sample data)
            matches = stored != null && stored.equals(password);
        }
        return matches ? userMapper.toDto(user) : null;
    }

    @Override
    @Transactional(readOnly = true)
    public UserDto getUserById(int id) {
        User user = userRepository.findById(id);
        return userMapper.toDto(user);
    }

    @Override
    @Transactional(readOnly = true)
    public UserDto getUserByEmail(String email) {
        if (email == null) return null;
        User user = userRepository.findByEmail(email.trim());
        return userMapper.toDto(user);
    }

    @Override
    @Transactional(readOnly = true)
    public List<UserDto> getAllUsers() {
        List<User> users = userRepository.findAll();
        return userMapper.toDtoList(users);
    }

    @Override
    @Transactional
    public void updateUser(UserDto userDto) {
        User existing = userRepository.findById(userDto.getId());
        if (existing != null) {
            if (userDto.getName() != null) existing.setName(userDto.getName());
            if (userDto.getEmail() != null) existing.setEmail(userDto.getEmail());
            if (userDto.getPassword() != null && !userDto.getPassword().trim().isEmpty()) {
                // Hash new password
                existing.setPassword(passwordEncoder.encode(userDto.getPassword()));
            }
            if (userDto.getProfileImage() != null) existing.setProfileImage(userDto.getProfileImage());
            if (userDto.getDefaultRole() != null) existing.setDefaultRole(userDto.getDefaultRole());
            existing.setUpdatedAt(new Date());
            userRepository.update(existing);
        }
    }

    @Override
    @Transactional
    public void deactivateUser(int id) {
        User user = userRepository.findById(id);
        if (user != null) {
            user.setActive(false);
            user.setUpdatedAt(new Date());
            userRepository.update(user);
        }
    }
}
