package com.college.skincare.repository;

import com.college.skincare.model.BeautyTip;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface BeautyTipRepository extends JpaRepository<BeautyTip, Integer> {
    List<BeautyTip> findByCategoryIdOrderByIdAsc(Integer categoryId);
    List<BeautyTip> findByProfessionalIdOrderByIdAsc(Integer professionalId);
}
