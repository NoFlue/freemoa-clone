package com.example.freemoa.dto;

import com.example.freemoa.domain.User;

public record LoginResponse(
        Long id,
        String email,
        String name,
        String roleCode,
        String roleName
) {
    public static LoginResponse from(User user) {
        return new LoginResponse(
                user.getId(),
                user.getEmail(),
                user.getName(),
                user.getRole().getRoleCode(),
                user.getRole().getRoleName()
        );
    }
}