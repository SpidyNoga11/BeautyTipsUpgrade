package com.college.skincare.model;

import jakarta.persistence.*;

/** טבלת tip_categories – קטגוריות עצות (בעיקר לפי סוג עור: שומני, יבש וכו'). */
@Entity
@Table(name = "tip_categories")
public class TipCategory {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(name = "title", nullable = false, length = 100, unique = true)
    private String title;

    @Column(name = "description", length = 255)
    private String description;

    protected TipCategory() {
    }

    public TipCategory(String title, String description) {
        this.title = title;
        this.description = description;
    }

    public Integer getId() { return id; }
    public String getTitle() { return title; }
    public String getDescription() { return description; }
}
