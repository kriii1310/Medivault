package com.medivault.repository;

import com.medivault.model.OtpRecord;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;
import java.time.LocalDateTime;
import java.util.Optional;

@Repository
public interface OtpRepository extends JpaRepository<OtpRecord, Long> {

    Optional<OtpRecord> findTopByEmailAndTypeAndUsedFalseOrderByCreatedAtDesc(
        String email, OtpRecord.OtpType type);

    @Modifying
    @Transactional
    @Query("UPDATE OtpRecord o SET o.used = true WHERE o.email = :email AND o.type = :type")
    void markAllUsedByEmailAndType(String email, OtpRecord.OtpType type);

    @Modifying
    @Transactional
    void deleteByExpiresAtBefore(LocalDateTime dateTime);
}
