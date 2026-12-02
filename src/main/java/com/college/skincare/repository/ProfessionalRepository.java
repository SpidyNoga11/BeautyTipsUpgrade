package com.college.skincare.repository;

import com.college.skincare.model.Professional;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ProfessionalRepository extends JpaRepository<Professional, Integer> {

    /** אנשי המקצוע שכתבו עצות בקטגוריה מסוימת (למשל: מומחים לעור שומני). */
    @Query("select distinct t.professional from BeautyTip t where t.category.id = :categoryId")
    List<Professional> findByTipCategory(@Param("categoryId") Integer categoryId);

    Optional<Professional> findByEmailIgnoreCase(String email);

    boolean existsByEmailIgnoreCase(String email);

    boolean existsByLicenseNumberIgnoreCase(String licenseNumber);
}
