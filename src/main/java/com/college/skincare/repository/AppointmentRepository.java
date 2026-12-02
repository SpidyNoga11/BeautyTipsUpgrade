package com.college.skincare.repository;

import com.college.skincare.model.Appointment;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface AppointmentRepository extends JpaRepository<Appointment, Integer> {

    List<Appointment> findByUserIdOrderByAppointmentTimeAsc(Integer userId);

    List<Appointment> findByProfessionalIdOrderByAppointmentTimeAsc(Integer professionalId);

    boolean existsByProfessionalIdAndAppointmentTime(Integer professionalId, LocalDateTime appointmentTime);

    /**
     * דרישת מערכת 3.1: רק תורים פנויים (AVAILABLE) שמועדם טרם עבר,
     * עם סינון אופציונלי לפי איש מקצוע ולפי סוג טיפול. כל הערכים נשלחים כפרמטרים (Prepared Statement).
     */
    @Query("""
            select a from Appointment a
            where a.status = com.college.skincare.model.AppointmentStatus.AVAILABLE
              and a.appointmentTime > :now
              and (:professionalId is null or a.professional.id = :professionalId)
              and (:treatmentType is null or a.treatmentType = :treatmentType)
            order by a.appointmentTime asc""")
    List<Appointment> findAvailable(@Param("now") LocalDateTime now,
                                    @Param("professionalId") Integer professionalId,
                                    @Param("treatmentType") String treatmentType);

    /** סוגי הטיפול שיש להם כרגע תורים פנויים (לסינון במסך). */
    @Query("""
            select distinct a.treatmentType from Appointment a
            where a.status = com.college.skincare.model.AppointmentStatus.AVAILABLE and a.appointmentTime > :now
            order by a.treatmentType""")
    List<String> findAvailableTreatmentTypes(@Param("now") LocalDateTime now);

    /**
     * דרישת מערכת 3.2: נעילת שורת התור (SELECT ... FOR UPDATE) בזמן השריון,
     * כך ששתי לקוחות לא יכולות לשריין את אותו תור במקביל.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select a from Appointment a where a.id = :id")
    Optional<Appointment> findByIdForUpdate(@Param("id") Integer id);
}
