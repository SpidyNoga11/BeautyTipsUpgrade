package com.college.skincare.controller;

import com.college.skincare.dto.Dtos.*;
import com.college.skincare.service.TipService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

/** דרישת משתמש 2: קטגוריות / סוגי עור ועצות טיפוח חתומות. */
@RestController
@RequestMapping("/api")
public class GuideController {

    private final TipService tips;

    public GuideController(TipService tips) {
        this.tips = tips;
    }

    /** דרישת מערכת 2.1 */
    @GetMapping("/categories")
    public List<CategoryResponse> categories() {
        return tips.listCategories();
    }

    /** דרישות מערכת 2.2–2.3 */
    @GetMapping("/categories/{id}/guide")
    public GuideResponse guide(@PathVariable Integer id) {
        return tips.guide(id);
    }

    @GetMapping("/tips")
    public List<TipResponse> tips(@RequestParam Integer categoryId) {
        return tips.tipsByCategory(categoryId);
    }
}
