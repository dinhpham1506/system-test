package com.systemretail.user.service;

import com.systemretail.user.dtos.AuthResponse;
import com.systemretail.user.dtos.LoginRequest;
import com.systemretail.user.dtos.RegisterRequest;

public interface AuthService {

    AuthResponse register(RegisterRequest request);

    AuthResponse login(LoginRequest request);
}
