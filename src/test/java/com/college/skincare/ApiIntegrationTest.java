package com.college.skincare;

import com.college.skincare.service.TipService;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockHttpSession;
import org.springframework.test.annotation.DirtiesContext;
import org.springframework.test.web.servlet.MockMvc;

import java.time.LocalDateTime;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** בדיקות אינטגרציה – כל בדיקה ממופה לדרישה במסמך הדרישות. */
@SpringBootTest
@AutoConfigureMockMvc
@DirtiesContext(classMode = DirtiesContext.ClassMode.AFTER_EACH_TEST_METHOD)
class ApiIntegrationTest {

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JdbcTemplate jdbc;

    // ---------- עזרים ----------

    private JsonNode getJson(String url) throws Exception {
        return json.readTree(mvc.perform(get(url)).andReturn().getResponse().getContentAsString());
    }

    private MockHttpSession login(String url, String email, String password) throws Exception {
        return (MockHttpSession) mvc.perform(post(url).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"%s\",\"password\":\"%s\"}".formatted(email, password)))
                .andExpect(status().isOk())
                .andReturn().getRequest().getSession(false);
    }

    /** לקוחת הדוגמה (id=1). */
    private MockHttpSession shira() throws Exception {
        return login("/api/users/login", "shira@example.com", "123456");
    }

    /** איש מקצוע לדוגמה – דנה לוי (id=1). */
    private MockHttpSession dana() throws Exception {
        return login("/api/professionals/login", "dana@example.com", "123456");
    }

    private MockHttpSession registerNoa() throws Exception {
        mvc.perform(post("/api/users/register").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"fullName\":\"נועה\",\"email\":\"noa@example.com\",\"password\":\"secret12\"}"))
                .andExpect(status().isCreated());
        return login("/api/users/login", "noa@example.com", "secret12");
    }

    private int firstAvailableSlotId() throws Exception {
        return getJson("/api/appointments/available").get(0).get("id").asInt();
    }

    // ---------- מבנה מסד הנתונים ----------

    @Test
    void schemaMatchesErd() {
        assertThat(jdbc.queryForList(
                "select column_name from information_schema.columns where table_name = 'beauty_tips' order by ordinal_position",
                String.class))
                .containsExactly("id", "category_id", "professional_id", "tip_title", "content", "recommended_product");
        assertThat(jdbc.queryForList(
                "select column_name from information_schema.columns where table_name = 'appointments' order by ordinal_position",
                String.class))
                .containsExactly("id", "professional_id", "appointment_time", "treatment_type", "status", "user_id");
        assertThat(jdbc.queryForList(
                "select column_name from information_schema.columns where table_name = 'professionals' order by ordinal_position",
                String.class))
                .containsExactly("id", "full_name", "specialty", "email", "password_hash", "clinic_location", "license_number");
        assertThat(jdbc.queryForObject("select count(*) from licensed_professionals", Integer.class)).isGreaterThan(40);
    }

    // ---------- דרישת משתמש 1 + אילוץ אבטחה ----------

    @Test
    void ur1_registerAndLogin_passwordStoredAsBcryptAndNeverReturned() throws Exception {
        mvc.perform(post("/api/users/register").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"fullName\":\"מאיה\",\"email\":\"maya@example.com\",\"password\":\"secret12\"}"))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.passwordHash").doesNotExist())
                .andExpect(jsonPath("$.createdAt").isNotEmpty());

        String hash = jdbc.queryForObject("select password_hash from users where email = 'maya@example.com'", String.class);
        assertThat(hash).startsWith("$2a$").isNotEqualTo("secret12");

        login("/api/users/login", "maya@example.com", "secret12");
        mvc.perform(post("/api/users/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"maya@example.com\",\"password\":\"wrong!!\"}"))
                .andExpect(status().isConflict());
    }

    @Test
    void ur1_registrationValidation() throws Exception {
        mvc.perform(post("/api/users/register").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"fullName\":\"\",\"email\":\"bad\",\"password\":\"1\"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.email").exists())
                .andExpect(jsonPath("$.fields.password").exists());
        mvc.perform(post("/api/users/register").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"fullName\":\"שירה\",\"email\":\"SHIRA@example.com\",\"password\":\"123456\"}"))
                .andExpect(status().isConflict());
    }

    // ---------- דרישת משתמש 2 / דרישות מערכת 2.1–2.3 ----------

    @Test
    void sr21_sr22_categoryGuideShowsTipsWithProductAndSigningProfessional() throws Exception {
        mvc.perform(get("/api/categories"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].title").value("עור שומני"));

        mvc.perform(get("/api/categories/1/guide"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.category.title").value("עור שומני"))
                .andExpect(jsonPath("$.tips[0].content").isNotEmpty())
                .andExpect(jsonPath("$.tips[0].recommendedProduct").isNotEmpty())
                .andExpect(jsonPath("$.tips[0].professionalName").isNotEmpty())
                .andExpect(jsonPath("$.tips[0].professionalSpecialty").isNotEmpty())
                .andExpect(jsonPath("$.emptyMessage").isEmpty());
    }

    @Test
    void sr23_categoryWithoutTipsShowsClearMessage() throws Exception {
        Integer lips = jdbc.queryForObject("select id from tip_categories where title = ?", Integer.class, "טיפוח שפתיים");
        mvc.perform(get("/api/categories/" + lips + "/guide"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.tips.length()").value(0))
                .andExpect(jsonPath("$.emptyMessage").value(TipService.NO_TIPS_MESSAGE));
    }

    // ---------- דרישת משתמש 3 / דרישות מערכת 3.1–3.3 ----------

    @Test
    void sr31_listShowsOnlyFutureAvailableSlotsWithTreatmentAndProfessional() throws Exception {
        // a slot that already passed, and a slot that is already booked – neither may be listed
        jdbc.update("insert into appointments (professional_id, appointment_time, treatment_type, status, user_id) "
                + "values (1, ?, 'מועד שעבר', 'AVAILABLE', null)", LocalDateTime.now().minusDays(1));
        jdbc.update("insert into appointments (professional_id, appointment_time, treatment_type, status, user_id) "
                + "values (1, ?, 'תור תפוס', 'BOOKED', 1)", LocalDateTime.now().plusDays(3));

        JsonNode list = getJson("/api/appointments/available");
        assertThat(list.size()).isGreaterThan(0);
        list.forEach(a -> {
            assertThat(a.get("status").asText()).isEqualTo("AVAILABLE");
            assertThat(LocalDateTime.parse(a.get("appointmentTime").asText())).isAfter(LocalDateTime.now());
            assertThat(a.get("treatmentType").asText()).isNotBlank();
            assertThat(a.get("professionalName").asText()).isNotBlank();
        });
        assertThat(list.toString()).doesNotContain("מועד שעבר").doesNotContain("תור תפוס");
    }

    @Test
    void ur3_filterByProfessionalAndTreatmentType() throws Exception {
        getJson("/api/appointments/available?professionalId=2")
                .forEach(a -> assertThat(a.get("professionalId").asInt()).isEqualTo(2));
        String type = getJson("/api/appointments/treatment-types").get(0).asText();
        JsonNode byType = json.readTree(mvc.perform(get("/api/appointments/available").param("treatmentType", type))
                .andReturn().getResponse().getContentAsString());
        assertThat(byType.size()).isGreaterThan(0);
        byType.forEach(a -> assertThat(a.get("treatmentType").asText()).isEqualTo(type));
    }

    @Test
    void sr32_sr33_bookingMarksSlotTakenPreventsDoubleBookingAndShowsInMyAppointments() throws Exception {
        int slot = firstAvailableSlotId();
        MockHttpSession shira = shira();

        mvc.perform(post("/api/appointments/" + slot + "/book").session(shira))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("BOOKED"))
                .andExpect(jsonPath("$.userId").value(1));

        // another client cannot book the same slot
        mvc.perform(post("/api/appointments/" + slot + "/book").session(registerNoa()))
                .andExpect(status().isConflict());

        // it disappears from the free list and appears in "my appointments"
        assertThat(getJson("/api/appointments/available").findValuesAsText("id")).doesNotContain(String.valueOf(slot));
        mvc.perform(get("/api/users/1/appointments").session(shira))
                .andExpect(jsonPath("$[0].id").value(slot));
    }

    // ---------- דרישת משתמש 4 ----------

    @Test
    void ur4_clientCancelsFutureAppointmentAndSlotBecomesFreeAgain() throws Exception {
        int slot = firstAvailableSlotId();
        MockHttpSession shira = shira();
        mvc.perform(post("/api/appointments/" + slot + "/book").session(shira)).andExpect(status().isOk());

        mvc.perform(patch("/api/appointments/" + slot + "/cancel").session(shira))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("AVAILABLE"));
        assertThat(getJson("/api/appointments/available").findValuesAsText("id")).contains(String.valueOf(slot));
    }

    @Test
    void ur4_pastAppointmentCannotBeCancelled() throws Exception {
        jdbc.update("insert into appointments (professional_id, appointment_time, treatment_type, status, user_id) "
                + "values (1, ?, 'x', 'BOOKED', 1)", LocalDateTime.now().minusDays(2));
        Integer past = jdbc.queryForObject("select max(id) from appointments", Integer.class);
        mvc.perform(patch("/api/appointments/" + past + "/cancel").session(shira()))
                .andExpect(status().isConflict());
    }

    // ---------- הרשאות ----------

    @Test
    void onlyTheLoggedInClientCanBookViewAndCancelHerOwnAppointments() throws Exception {
        int slot = firstAvailableSlotId();
        mvc.perform(post("/api/appointments/" + slot + "/book")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/users/1")).andExpect(status().isUnauthorized());

        MockHttpSession shira = shira();
        mvc.perform(post("/api/appointments/" + slot + "/book").session(shira)).andExpect(status().isOk());

        MockHttpSession noa = registerNoa();
        mvc.perform(get("/api/users/1").session(noa)).andExpect(status().isForbidden());
        mvc.perform(get("/api/users/1/appointments").session(noa)).andExpect(status().isForbidden());
        mvc.perform(patch("/api/appointments/" + slot + "/cancel").session(noa)).andExpect(status().isForbidden());

        mvc.perform(post("/api/users/logout").session(shira)).andExpect(status().isNoContent());
        mvc.perform(get("/api/users/me").session(shira)).andExpect(status().isUnauthorized());
    }

    // ---------- דרישת משתמש 5 ----------

    @Test
    void ur5_professionalAreaRequiresProfessionalLogin() throws Exception {
        String slot = "{\"appointmentTime\":\"%s\",\"treatmentType\":\"פילינג\"}".formatted(LocalDateTime.now().plusDays(40));
        mvc.perform(post("/api/professionals/me/slots").contentType(MediaType.APPLICATION_JSON).content(slot))
                .andExpect(status().isUnauthorized());
        mvc.perform(post("/api/professionals/me/slots").session(shira()).contentType(MediaType.APPLICATION_JSON).content(slot))
                .andExpect(status().isUnauthorized());
        mvc.perform(post("/api/professionals/login").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"email\":\"dana@example.com\",\"password\":\"wrong\"}"))
                .andExpect(status().isConflict());
    }

    // ---------- הרשמת איש מקצוע עם אימות רישיון ----------

    private String proRegistration(String name, String license, String clinic, String email) {
        return "{\"fullName\":\"%s\",\"licenseNumber\":\"%s\",\"clinicLocation\":\"%s\",\"email\":\"%s\",\"password\":\"secret12\"}"
                .formatted(name, license, clinic, email);
    }

    @Test
    void licensedProfessionalCanRegisterWithClinicAndIsLoggedIn() throws Exception {
        MockHttpSession session = (MockHttpSession) mvc.perform(post("/api/professionals/register")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("נועה פרידמן", "cos-2020-11873", "רמת גן, ביאליק 10", "noa.f@example.com")))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.licenseNumber").value("COS-2020-11873"))
                .andExpect(jsonPath("$.clinicLocation").value("רמת גן, ביאליק 10"))
                .andExpect(jsonPath("$.specialty").value("קוסמטיקאית – טיפולי אנטי-אייג'ינג")) // official specialty from the registry
                .andExpect(jsonPath("$.passwordHash").doesNotExist())
                .andReturn().getRequest().getSession(false);
        mvc.perform(get("/api/professionals/me").session(session)).andExpect(status().isOk());
    }

    @Test
    void registrationIsRejectedWhenTheProfessionalIsNotLicensed() throws Exception {
        // unknown license number
        mvc.perform(post("/api/professionals/register").contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("מישהי", "COS-1999-00000", "תל אביב", "a@example.com")))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.error").value("מספר הרישיון לא נמצא במאגר אנשי המקצוע המורשים"));
        // the name does not match the license owner
        mvc.perform(post("/api/professionals/register").contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("שם אחר", "COS-2021-12690", "תל אביב", "b@example.com")))
                .andExpect(status().isConflict());
        // expired license
        mvc.perform(post("/api/professionals/register").contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("אורית דהן", "COS-2010-05521", "חולון", "c@example.com")))
                .andExpect(status().isConflict());
        // license already belongs to an existing account
        mvc.perform(post("/api/professionals/register").contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("דנה לוי", "COS-2019-10452", "תל אביב", "d@example.com")))
                .andExpect(status().isConflict());
        // clinic location is required
        mvc.perform(post("/api/professionals/register").contentType(MediaType.APPLICATION_JSON)
                        .content(proRegistration("מאיה גולן", "COS-2021-12690", "", "e@example.com")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.clinicLocation").exists());
    }

    @Test
    void ur5_professionalAddsFreeSlotPublishesTipAndSeesHerBookings() throws Exception {
        MockHttpSession dana = dana();
        String time = LocalDateTime.now().plusDays(40).withHour(10).withMinute(0).withSecond(0).withNano(0).toString();
        String slot = "{\"appointmentTime\":\"%s\",\"treatmentType\":\"פילינג עדין\"}".formatted(time);

        int id = json.readTree(mvc.perform(post("/api/professionals/me/slots").session(dana)
                        .contentType(MediaType.APPLICATION_JSON).content(slot))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("AVAILABLE"))
                .andReturn().getResponse().getContentAsString()).get("id").asInt();
        mvc.perform(post("/api/professionals/me/slots").session(dana).contentType(MediaType.APPLICATION_JSON).content(slot))
                .andExpect(status().isConflict()); // same time twice
        assertThat(getJson("/api/appointments/available").findValuesAsText("id")).contains(String.valueOf(id));

        // publish a tip under her own name
        Integer lips = jdbc.queryForObject("select id from tip_categories where title = ?", Integer.class, "טיפוח שפתיים");
        mvc.perform(post("/api/professionals/me/tips").session(dana).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"categoryId\":%d,\"tipTitle\":\"באלם לילה\",\"content\":\"שכבה עבה לפני השינה\",\"recommendedProduct\":\"באלם שפתיים\"}".formatted(lips)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.professionalName").value("דנה לוי"));

        // a client books the new slot, and Dana sees it in her calendar with the client's name
        mvc.perform(post("/api/appointments/" + id + "/book").session(shira())).andExpect(status().isOk());
        JsonNode calendar = json.readTree(mvc.perform(get("/api/professionals/me/appointments").session(dana))
                .andExpect(status().isOk()).andReturn().getResponse().getContentAsString());
        JsonNode booked = null;
        for (JsonNode a : calendar) if (a.get("id").asInt() == id) booked = a;
        assertThat(booked).isNotNull();
        assertThat(booked.get("status").asText()).isEqualTo("BOOKED");
        assertThat(booked.get("userName").asText()).isEqualTo("שירה ישראלי");
    }
}
