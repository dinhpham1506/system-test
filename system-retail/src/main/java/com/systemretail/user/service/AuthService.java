package com.systemretail.user.service;

import com.systemretail.user.dto.AuthResponse;
import com.systemretail.user.dto.LoginRequest;
import com.systemretail.user.dto.RegisterRequest;

public interface AuthService {

    AuthResponse register(RegisterRequest request);

    AuthResponse login(LoginRequest request);
}
