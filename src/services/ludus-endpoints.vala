/* ludus-endpoints.vala
 *
 * Copyright 2026 000exploit
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

namespace Opensprogskole {

    /* The LUDUS REST surface on the API gateway. The official app builds every
     * path from the template
     *     {gateway}/rest/internal/mobile/{feature}/{role}/{userId}/{resource}
     * where {role} is one of KURSIST (student), LAERER (teacher), MEDARBEJDER
     * (staff). These methods return the full path after the gateway; the client
     * prepends LudusConfig.API_GATEWAY. */
    namespace LudusEndpoints {

        public const string PREFIX = "/rest/internal/mobile";

        // --- role-scoped bases --------------------------------------------------
        // The role segment (KURSIST / LAERER / MEDARBEJDER) is resolved from the
        // JWT realm_access.roles by the caller.

        public static string user_base (string user_id) {
            return PREFIX + "/user/v1/" + user_id;
        }

        public static string bruger_base (string user_id, string role) {
            return PREFIX + "/fravaer/v1/bruger/" + role + "/" + user_id;
        }

        public static string time_reg_base (string user_id) {
            return PREFIX + "/time-registration/v1/bruger/" + user_id;
        }

        // --- app config (configurations/v1) -------------------------------------

        public const string CONFIGURATIONS = PREFIX + "/configurations/v1";
        public static string get_keys () { return CONFIGURATIONS + "/pages/getKeys"; }
        public static string get_configuration () { return CONFIGURATIONS + "/pages/getConfiguration"; }

        // --- user & device (user/v1) --------------------------------------------

        public static string create_device (string user_id) {
            return user_base (user_id) + "/createOrUpdateMobileUserAndDevices";
        }
        public static string check_device (string user_id) {
            return user_base (user_id) + "/checkValidFcmTokenAndDevice";
        }
        public static string delete_device (string user_id) {
            return user_base (user_id) + "/deleteMobileDevice";
        }

        // --- messages (besked/v1) -----------------------------------------------

        public static string messages (string user_id) {
            return PREFIX + "/besked/v1/beskeder/" + user_id + "/";
        }
        public static string messages_count (string user_id) {
            return PREFIX + "/besked/v1/beskeder/count/" + user_id + "/";
        }
        public static string reply (int message_id) {
            return PREFIX + "/besked/v1/reply/" + message_id.to_string () + "/";
        }
        public static string mark_read (string user_id, int message_id) {
            return PREFIX + "/besked/v1/markAsRead/" + user_id + "/" + message_id.to_string ();
        }
        public static string mark_unread (string user_id, int message_id) {
            return PREFIX + "/besked/v1/markAsUnread/" + user_id + "/" + message_id.to_string ();
        }

        // --- tasks (opgave/v1) --------------------------------------------------

        public static string tasks (string user_id, string role) {
            return PREFIX + "/opgave/v1/opgaver/" + role + "/" + user_id + "/";
        }

        // --- timetable (skema/v1) -----------------------------------------------

        public static string timetable_elements (string user_id) {
            return PREFIX + "/skema/v1/skemaElementer/" + user_id + "/";
        }
        public static string timetable_detail (string element_type, string user_id,
                                                string element_id) {
            return PREFIX + "/skema/v1/" + element_type + "/" + user_id + "/" + element_id + "/";
        }

        // --- absence (fravaer/v1) — student role --------------------------------

        public static string absence (string user_id, string role) {
            return bruger_base (user_id, role);
        }
        public static string absence_reasons (string user_id, string role) {
            return bruger_base (user_id, role) + "/fravaersaarsager";
        }
        public static string absence_modify_access (string user_id, string role) {
            return bruger_base (user_id, role) + "/fravaersaarsager/has-modify-access";
        }
        public static string missing_absence_list (string user_id, string role) {
            return bruger_base (user_id, role) + "/manglendefravaersaarsager";
        }
        public static string missing_absence_count (string user_id, string role) {
            return bruger_base (user_id, role) + "/manglendefravaersaarsager/count";
        }

        // --- absence — teacher role ---------------------------------------------

        public static string absence_codes () {
            return PREFIX + "/fravaer/v1/absenceCodes";
        }
        public static string absence_overview (string user_id) {
            return PREFIX + "/fravaer/v1/bruger/LAERER/" + user_id
                   + "/fravaersoversigt/missing-registration-dates";
        }
        public static string absence_details (string lesson_type, string element_id) {
            return PREFIX + "/lessons/v1/" + lesson_type + "/" + element_id + "/absenceDetails";
        }
        public static string absence_registration (string element_id) {
            return PREFIX + "/lessons/v1/LAERER/" + element_id + "/absenceRegistration";
        }
        public static string mark_all_present (string lesson_type, string element_id) {
            return PREFIX + "/lessons/v1/" + lesson_type + "/" + element_id + "/markAllStudentsPresent";
        }

        // --- students -----------------------------------------------------------

        public static string profile_pictures (string student_ids) {
            return PREFIX + "/students/v1/" + student_ids + "/profile-picture";
        }

        // --- time registration (teacher) ----------------------------------------
        // NOTE: the official app has the typo "calenderOverview" (missing 'n').

        public static string time_registration_calendar (string user_id) {
            return time_reg_base (user_id) + "/calenderOverview";
        }
        public static string time_registration_config (string user_id) {
            return time_reg_base (user_id) + "/userTimeRegistrationConfig";
        }
        public static string time_registration (string user_id) {
            return time_reg_base (user_id) + "/timeRegistration";
        }
        public static string time_registration_update (string user_id, int id) {
            return time_reg_base (user_id) + "/timeRegistration/" + id.to_string ();
        }
        public static string time_registration_delete (string user_id, int id) {
            return time_reg_base (user_id) + "/timeRegistrations/" + id.to_string ();
        }

        /* The user-facing name of the operation behind `path`, or null when it
         * isn't one of ours — feeds the error reporter's friendly summaries. */
        public unowned string? describe (string path) {
            if (path.contains ("/rest/internal/mobile/user/v1")) return _("Device");
            if (path.contains ("/besked/v1")) return _("Messages");
            if (path.contains ("/opgave/v1")) return _("Assignments");
            if (path.contains ("/skema/v1")) return _("Timetable");
            if (path.contains ("/fravaer/v1")) return _("Absence");
            if (path.contains ("/lessons/v1")) return _("Absence");
            if (path.contains ("/students/v1")) return _("Profile picture");
            if (path.contains ("/time-registration/v1")) return _("Time registration");
            if (path.contains ("/configurations/v1")) return _("Configuration");
            return null;
        }
    }
}
