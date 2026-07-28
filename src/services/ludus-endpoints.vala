/* ludus-endpoints.vala
 *
 * Copyright 2026 000exploit
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software License, either version 3 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

namespace Opensprogskole {

    /* The LUDUS REST surface on the API gateway. Mirrors the UMS provider's
     * design (see UmsEndpoints): an enum of every endpoint for typed error
     * checking, path-builder functions, and describe() for the error
     * reporter's friendly summaries.
     *
     * The official app builds every path from the template
     *     {gateway}/rest/internal/mobile/{feature}/{role}/{userId}/{resource}
     * where {role} is one of KURSIST (student), LAERER (teacher), MEDARBEJDER
     * (staff). Each builder returns the full path after the gateway; the client
     * prepends LudusConfig.API_GATEWAY. */
    namespace LudusEndpoints {

        public const string PREFIX = "/rest/internal/mobile";

        /* Typed identity of one endpoint. Carried on every request so the client
         * can report failures by name (see describe) and callers can match on
         * the kind (e.g. retry rules) without parsing paths. */
        public enum Endpoint {
            // Bootstrap / config (unauthenticated or pre-auth).
            SCHOOLS,
            CONFIG_KEYS,
            CONFIG_GET,
            // User & device.
            CREATE_DEVICE,
            CHECK_DEVICE,
            DELETE_DEVICE,
            USER_INFO,
            // Messages (besked/v1).
            MESSAGES,
            MESSAGES_COUNT,
            REPLY,
            MARK_READ,
            MARK_UNREAD,
            // Tasks (opgave/v1).
            TASKS,
            // Timetable (skema/v1).
            TIMETABLE,
            TIMETABLE_DETAIL,
            // Absence (fravaer/v1) — student role.
            ABSENCE,
            ABSENCE_REASONS,
            ABSENCE_MODIFY_ACCESS,
            MISSING_ABSENCE_LIST,
            MISSING_ABSENCE_COUNT,
            // Absence — teacher role.
            ABSENCE_CODES,
            ABSENCE_OVERVIEW,
            ABSENCE_DETAILS,
            ABSENCE_REGISTRATION,
            MARK_ALL_PRESENT,
            // Students.
            PROFILE_PICTURES,
            // Time registration (teacher).
            TIME_REG_CALENDAR,
            TIME_REG_CONFIG,
            TIME_REG,
            TIME_REG_UPDATE,
            TIME_REG_DELETE,
        }

        /* The user-facing name of `endpoint`, or "Request" for an unknown one —
         * feeds ErrorReporter's friendly summaries (see
         * LudusClient.describe). Exhaustive over the enum. */
        public unowned string describe (Endpoint endpoint) {
            switch (endpoint) {
                case Endpoint.SCHOOLS:               return _("Schools");
                case Endpoint.CONFIG_KEYS:           return _("Configuration");
                case Endpoint.CONFIG_GET:            return _("Configuration");
                case Endpoint.CREATE_DEVICE:         return _("Device");
                case Endpoint.CHECK_DEVICE:          return _("Device");
                case Endpoint.DELETE_DEVICE:         return _("Device");
                case Endpoint.USER_INFO:             return _("Profile");
                case Endpoint.MESSAGES:              return _("Messages");
                case Endpoint.MESSAGES_COUNT:        return _("Messages");
                case Endpoint.REPLY:                 return _("Messages");
                case Endpoint.MARK_READ:             return _("Messages");
                case Endpoint.MARK_UNREAD:           return _("Messages");
                case Endpoint.TASKS:                 return _("Assignments");
                case Endpoint.TIMETABLE:             return _("Timetable");
                case Endpoint.TIMETABLE_DETAIL:      return _("Timetable");
                case Endpoint.ABSENCE:               return _("Absence");
                case Endpoint.ABSENCE_REASONS:       return _("Absence reasons");
                case Endpoint.ABSENCE_MODIFY_ACCESS: return _("Absence reasons");
                case Endpoint.MISSING_ABSENCE_LIST:  return _("Absence");
                case Endpoint.MISSING_ABSENCE_COUNT: return _("Absence");
                case Endpoint.ABSENCE_CODES:         return _("Absence codes");
                case Endpoint.ABSENCE_OVERVIEW:      return _("Absence");
                case Endpoint.ABSENCE_DETAILS:       return _("Absence");
                case Endpoint.ABSENCE_REGISTRATION:  return _("Report absence");
                case Endpoint.MARK_ALL_PRESENT:      return _("Absence");
                case Endpoint.PROFILE_PICTURES:      return _("Profile picture");
                case Endpoint.TIME_REG_CALENDAR:     return _("Time registration");
                case Endpoint.TIME_REG_CONFIG:       return _("Time registration");
                case Endpoint.TIME_REG:              return _("Time registration");
                case Endpoint.TIME_REG_UPDATE:       return _("Time registration");
                case Endpoint.TIME_REG_DELETE:       return _("Time registration");
                default:                             return _("Request");
            }
        }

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
        public static string path_config_keys () { return CONFIGURATIONS + "/pages/getKeys"; }
        public static string path_config_get () { return CONFIGURATIONS + "/pages/getConfiguration"; }

        // --- user & device (user/v1) --------------------------------------------

        public static string path_create_device (string user_id) {
            return user_base (user_id) + "/createOrUpdateMobileUserAndDevices";
        }
        public static string path_check_device (string user_id) {
            return user_base (user_id) + "/checkValidFcmTokenAndDevice";
        }
        public static string path_delete_device (string user_id) {
            return user_base (user_id) + "/deleteMobileDevice";
        }

        // --- messages (besked/v1) -----------------------------------------------

        public static string path_messages (string user_id) {
            return PREFIX + "/besked/v1/beskeder/" + user_id + "/";
        }
        public static string path_messages_count (string user_id) {
            return PREFIX + "/besked/v1/beskeder/count/" + user_id + "/";
        }
        public static string path_reply (int message_id) {
            return PREFIX + "/besked/v1/reply/" + message_id.to_string () + "/";
        }
        public static string path_mark_read (string user_id, int message_id) {
            return PREFIX + "/besked/v1/markAsRead/" + user_id + "/" + message_id.to_string ();
        }
        public static string path_mark_unread (string user_id, int message_id) {
            return PREFIX + "/besked/v1/markAsUnread/" + user_id + "/" + message_id.to_string ();
        }

        // --- tasks (opgave/v1) --------------------------------------------------

        public static string path_tasks (string user_id, string role) {
            return PREFIX + "/opgave/v1/opgaver/" + role + "/" + user_id + "/";
        }

        // --- timetable (skema/v1) -----------------------------------------------

        public static string path_timetable (string user_id) {
            return PREFIX + "/skema/v1/skemaElementer/" + user_id + "/";
        }
        public static string path_timetable_detail (string element_type, string user_id,
                                                     string element_id) {
            return PREFIX + "/skema/v1/" + element_type + "/" + user_id + "/" + element_id + "/";
        }

        // --- absence (fravaer/v1) — student role --------------------------------

        public static string path_absence (string user_id, string role) {
            return bruger_base (user_id, role);
        }
        public static string path_absence_reasons (string user_id, string role) {
            return bruger_base (user_id, role) + "/fravaersaarsager";
        }
        public static string path_absence_modify_access (string user_id, string role) {
            return bruger_base (user_id, role) + "/fravaersaarsager/has-modify-access";
        }
        public static string path_missing_absence_list (string user_id, string role) {
            return bruger_base (user_id, role) + "/manglendefravaersaarsager";
        }
        public static string path_missing_absence_count (string user_id, string role) {
            return bruger_base (user_id, role) + "/manglendefravaersaarsager/count";
        }

        // --- absence — teacher role ---------------------------------------------

        public static string path_absence_codes () {
            return PREFIX + "/fravaer/v1/absenceCodes";
        }
        public static string path_absence_overview (string user_id) {
            return PREFIX + "/fravaer/v1/bruger/LAERER/" + user_id
                   + "/fravaersoversigt/missing-registration-dates";
        }
        public static string path_absence_details (string lesson_type, string element_id) {
            return PREFIX + "/lessons/v1/" + lesson_type + "/" + element_id + "/absenceDetails";
        }
        public static string path_absence_registration (string element_id) {
            return PREFIX + "/lessons/v1/LAERER/" + element_id + "/absenceRegistration";
        }
        public static string path_mark_all_present (string lesson_type, string element_id) {
            return PREFIX + "/lessons/v1/" + lesson_type + "/" + element_id + "/markAllStudentsPresent";
        }

        // --- students -----------------------------------------------------------

        public static string path_profile_pictures (string student_ids) {
            return PREFIX + "/students/v1/" + student_ids + "/profile-picture";
        }

        // --- time registration (teacher) ----------------------------------------
        // NOTE: the official app has the typo "calenderOverview" (missing 'n').

        public static string path_time_reg_calendar (string user_id) {
            return time_reg_base (user_id) + "/calenderOverview";
        }
        public static string path_time_reg_config (string user_id) {
            return time_reg_base (user_id) + "/userTimeRegistrationConfig";
        }
        public static string path_time_reg (string user_id) {
            return time_reg_base (user_id) + "/timeRegistration";
        }
        public static string path_time_reg_update (string user_id, int id) {
            return time_reg_base (user_id) + "/timeRegistration/" + id.to_string ();
        }
        public static string path_time_reg_delete (string user_id, int id) {
            return time_reg_base (user_id) + "/timeRegistrations/" + id.to_string ();
        }
    }
}
