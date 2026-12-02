package com.college.skincare.service;

import com.college.skincare.dto.Dtos.*;
import com.college.skincare.exception.NotFoundException;
import com.college.skincare.model.BeautyTip;
import com.college.skincare.model.Professional;
import com.college.skincare.model.TipCategory;
import com.college.skincare.repository.BeautyTipRepository;
import com.college.skincare.repository.ProfessionalRepository;
import com.college.skincare.repository.TipCategoryRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/** קטגוריות (סוגי עור) ועצות טיפוח – כל עצה חתומה על ידי איש מקצוע וכוללת מוצר מומלץ. */
@Service
@Transactional
public class TipService {

    /** דרישת מערכת 2.3 – ההודעה כשעדיין אין עצות בקטגוריה. */
    public static final String NO_TIPS_MESSAGE = "טרם נוספו עצות בקטגוריה זו";

    private final TipCategoryRepository categories;
    private final BeautyTipRepository tips;
    private final ProfessionalRepository professionals;
    private final ProfessionalService professionalService;

    public TipService(TipCategoryRepository categories, BeautyTipRepository tips,
                      ProfessionalRepository professionals, ProfessionalService professionalService) {
        this.categories = categories;
        this.tips = tips;
        this.professionals = professionals;
        this.professionalService = professionalService;
    }

    /** דרישת מערכת 2.1: רשימת הנושאים / סוגי העור מתוך tip_categories. */
    @Transactional(readOnly = true)
    public List<CategoryResponse> listCategories() {
        return categories.findAll().stream().map(CategoryResponse::of).toList();
    }

    @Transactional(readOnly = true)
    public List<TipResponse> tipsByCategory(Integer categoryId) {
        getCategory(categoryId);
        return tipsOf(categoryId);
    }

    @Transactional(readOnly = true)
    public List<TipResponse> tipsByProfessional(Integer professionalId) {
        return tips.findByProfessionalIdOrderByIdAsc(professionalId).stream().map(TipResponse::of).toList();
    }

    /** דרישות מערכת 2.2–2.3: כל העצות של הקטגוריה, או הודעה ברורה אם אין עדיין. */
    @Transactional(readOnly = true)
    public GuideResponse guide(Integer categoryId) {
        TipCategory c = getCategory(categoryId);
        List<TipResponse> list = tipsOf(categoryId);
        return new GuideResponse(CategoryResponse.of(c), list,
                professionals.findByTipCategory(categoryId).stream().map(ProfessionalResponse::of).toList(),
                list.isEmpty() ? NO_TIPS_MESSAGE : null);
    }

    /** דרישת משתמש 5: איש המקצוע המחובר מפרסם עצה והמלצת מוצר תחת שמו. */
    public TipResponse addTip(TipRequest r, Integer professionalId) {
        TipCategory c = getCategory(r.categoryId());
        Professional p = professionalService.get(professionalId);
        return TipResponse.of(tips.save(new BeautyTip(c, p, r.tipTitle().trim(), r.content().trim(),
                r.recommendedProduct() == null || r.recommendedProduct().isBlank() ? null : r.recommendedProduct().trim())));
    }

    /** העצות של קטגוריה, ממוינות, כ-DTO (משותף ל-tipsByCategory ול-guide). */
    private List<TipResponse> tipsOf(Integer categoryId) {
        return tips.findByCategoryIdOrderByIdAsc(categoryId).stream().map(TipResponse::of).toList();
    }

    private TipCategory getCategory(Integer id) {
        return categories.findById(id).orElseThrow(() -> new NotFoundException("קטגוריה " + id + " לא נמצאה"));
    }
}
