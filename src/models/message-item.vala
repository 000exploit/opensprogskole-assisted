/* message-item.vala
 *
 * Copyright 2026 000exploit
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the GNU General Public License as published by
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

    /* One LUDUS message (besked). The official app's wire format is camelCase
     * Danish (beskedId, fromLaererName, …) — recovered from its StudentMessageModel
     * fromJson in the AOT snapshot. Types/nullability are UNVERIFIED (no message
     * body survived the compile), so every field falls back to a safe default
     * rather than throwing on a surprise. from_json maps the camelCase keys by
     * hand; gobject_deserialize can't (this project's models are snake_case). */
    public class MessageItem : GLib.Object {
        public int besked_id { get; set; default = 0; }
        public int besked_modtager_id { get; set; default = 0; }
        public string from_laerer_name { get; set; default = ""; }
        public string from_laerer_initialer { get; set; default = ""; }
        public string from_medarbejder_name { get; set; default = ""; }
        public string from_medarbejder_initialer { get; set; default = ""; }
        public string from_kursist_name { get; set; default = ""; }
        public string emne { get; set; default = ""; }
        public string tekst { get; set; default = ""; }
        public string dato { get; set; default = ""; }
        public bool read { get; set; default = false; }
        public bool reply_allowed { get; set; default = false; }
        public string message_type { get; set; default = ""; }
        public string message_category { get; set; default = ""; }
        public int attachment_count { get; set; default = 0; }
        public string last_reply_date { get; set; default = ""; }
        public string besked_oprindelse { get; set; default = ""; }
        public string modtager_initialer { get; set; default = ""; }
        public string modtager_name { get; set; default = ""; }

        public MessageItem () {}

        /* Map the camelCase JSON keys (left) onto our snake_case properties.
         * Each is read with a safe default so an unverified shape degrades to
         * "blank" rather than crashing. */
        public MessageItem.from_json (Json.Object obj) {
            besked_id = (int) obj.get_int_member_with_default ("beskedId", 0);
            besked_modtager_id = (int) obj.get_int_member_with_default ("beskedModtagerId", 0);
            from_laerer_name = obj.get_string_member_with_default ("fromLaererName", "");
            from_laerer_initialer = obj.get_string_member_with_default ("fromLaererInitialer", "");
            from_medarbejder_name = obj.get_string_member_with_default ("fromMedarbejderName", "");
            from_medarbejder_initialer = obj.get_string_member_with_default ("fromMedarbejderInitialer", "");
            from_kursist_name = obj.get_string_member_with_default ("fromKursistName", "");
            emne = obj.get_string_member_with_default ("emne", "");
            tekst = obj.get_string_member_with_default ("tekst", "");
            dato = obj.get_string_member_with_default ("dato", "");
            read = obj.get_boolean_member_with_default ("read", false);
            reply_allowed = obj.get_boolean_member_with_default ("replyAllowed", false);
            message_type = obj.get_string_member_with_default ("messageType", "");
            message_category = obj.get_string_member_with_default ("messageCategory", "");
            attachment_count = (int) obj.get_int_member_with_default ("attachmentCount", 0);
            last_reply_date = obj.get_string_member_with_default ("lastReplyDate", "");
            besked_oprindelse = obj.get_string_member_with_default ("beskedOprindelse", "");
            modtager_initialer = obj.get_string_member_with_default ("modtagerInitialer", "");
            modtager_name = obj.get_string_member_with_default ("modtagerName", "");
        }
    }
}
