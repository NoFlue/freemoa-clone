package com.example.freemoa.dto;

public record LoginRequest(
        String email,
        String password
) {
}