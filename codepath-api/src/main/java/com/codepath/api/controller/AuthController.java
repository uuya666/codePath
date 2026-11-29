package com.codepath.api.controller;

import com.codepath.api.config.WebConfig;
import com.codepath.common.api.ApiResponse;
import com.codepath.user.api.AuthDtos;
import com.codepath.user.application.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    @PostMapping("/register")
    public ApiResponse<AuthDtos.AuthResponse> register(@Valid @RequestBody AuthDtos.RegisterRequest req) {
        return ApiResponse.ok(authService.register(req));
    }

    @PostMapping("/login")
    public ApiResponse<AuthDtos.AuthResponse> login(@Valid @RequestBody AuthDtos.LoginRequest req) {
        return ApiResponse.ok(authService.login(req));
    }

    @GetMapping("/me")
    public ApiResponse<AuthDtos.ProfileView> me() {
        return ApiResponse.ok(authService.me(WebConfig.currentUserId()));
    }

    @PutMapping("/profile")
    public ApiResponse<AuthDtos.AuthResponse> updateProfile(@Valid @RequestBody AuthDtos.UpdateProfileRequest req) {
        return ApiResponse.ok(authService.updateProfile(WebConfig.currentUserId(), req));
    }

    @PutMapping("/password")
    public ApiResponse<Void> changePassword(@Valid @RequestBody AuthDtos.ChangePasswordRequest req) {
        authService.changePassword(WebConfig.currentUserId(), req);
        return ApiResponse.ok(null);
    }

    @PostMapping("/learning-path")
    public ApiResponse<AuthDtos.AuthResponse> selectPath(@Valid @RequestBody AuthDtos.SelectPathRequest req) {
        return ApiResponse.ok(authService.selectPath(WebConfig.currentUserId(), req));
    }
}
