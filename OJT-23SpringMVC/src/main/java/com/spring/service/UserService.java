package com.spring.service;

import com.spring.dto.UserDto;
import java.util.List;

public interface UserService {
    void register(UserDto userDto);
    UserDto login(String email, String password);
    UserDto getUserById(int id);
    UserDto getUserByEmail(String email);
    List<UserDto> getAllUsers();
    void updateUser(UserDto userDto);
    void deactivateUser(int id);
}
