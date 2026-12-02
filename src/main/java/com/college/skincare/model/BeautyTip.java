package com.college.skincare.model;

import jakarta.persistence.*;

/**
 * טבלת beauty_tips – עצת טיפוח בקטגוריה מסוימת, כתובה וחתומה על ידי איש מקצוע,
 * כולל מוצר מומלץ.
 */
@Entity
@Table(name = "beauty_tips")
public class BeautyTip {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @ManyToOne(optional = false, fetch = FetchType.EAGER)
    @JoinColumn(name = "category_id", nullable = false)
    private TipCategory category;

    @ManyToOne(optional = false, fetch = FetchType.EAGER)
    @JoinColumn(name = "professional_id", nullable = false)
    private Professional professional;

    @Column(name = "tip_title", nullable = false, length = 150)
    private String tipTitle;

    @Column(name = "content", nullable = false, columnDefinition = "TEXT")
    private String content;

    @Column(name = "recommended_product", length = 150)
    private String recommendedProduct;

    protected BeautyTip() {
    }

    public BeautyTip(TipCategory category, Professional professional, String tipTitle, String content,
                     String recommendedProduct) {
        this.category = category;
        this.professional = professional;
        this.tipTitle = tipTitle;
        this.content = content;
        this.recommendedProduct = recommendedProduct;
    }

    public Integer getId() { return id; }
    public TipCategory getCategory() { return category; }
    public Professional getProfessional() { return professional; }
    public String getTipTitle() { return tipTitle; }
    public String getContent() { return content; }
    public String getRecommendedProduct() { return recommendedProduct; }
}
