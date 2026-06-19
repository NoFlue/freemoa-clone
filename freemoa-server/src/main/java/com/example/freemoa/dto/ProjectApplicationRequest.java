package com.example.freemoa.dto;

public record ProjectApplicationRequest(
        String applicationContent,

        Integer workDurationDays,
        Integer proposedAmount,

        String skillType,
        String careerLevel,
        Integer headcount,
        Integer wagePerPerson
) {
}