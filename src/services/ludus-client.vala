/* ludus-client.vala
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
 * along with this program.  If not, see <https://www.gnu.org/licenses/>.
 *
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

namespace Opensprogskole {

    public errordomain LudusError {
        HTTP,          // non-200 from the API gateway
        MALFORMED,     // response wasn't the JSON we expected
        NOT_MAPPED     // endpoint known but its response shape isn't wired yet
    }

    /* Thin libsoup wrapper around the LUDUS API gateway. Holds the OIDC
     * id_token (JWT) and attaches it as a Bearer to every authed call — the
     * official app sends the *id_token*, not the access_token, as the Bearer.
     * The token itself is obtained/refreshed by LudusOidc, driven by
     * LudusProvider. Speaks raw JSON — turning it into models is the
     * provider's job.
     *
     * Every authed method takes the LudusEndpoints.Endpoint it serves so a
     * failed exchange can be reported by name (see report), mirroring the UMS
     * client (UmsClient.report → UmsEndpoints.describe).
     *
     * NOTE: the data endpoints' response shapes are partially mapped (see
     * docs/ludus-api.md). The token plumbing, the unauthenticated school
     * directory, and the reads/wires wired in LudusProvider are live. */
    public class LudusClient : GLib.Object {

        private const uint REQUEST_TIMEOUT_SECONDS = 25;

        private Soup.Session session = new Soup.Session () {
            timeout = REQUEST_TIMEOUT_SECONDS
        };

        // The OIDC id_token (JWT) — sent as the Bearer. NOTE: this is the
        // id_token, NOT the access_token; the official app uses id_token.
        public string bearer_token { get; set; default = ""; }
        // The authenticated user's id, inserted into path templates.
        public string user_id { get; set; default = ""; }
        // The chosen school's institution number, sent on authed requests to
        // scope them (header name is a best guess — see docs/ludus-api.md).
        public string institution_number { get; set; default = ""; }

        /* The Soup.Session, shared with LudusOidc so token calls reuse the same
         * connection pool and timeout. */
        public Soup.Session soup { get { return session; } }

        /* GET the unauthenticated school directory. Static (no token), so it can
         * run before sign-in to populate the picker. Returns a bare array of
         * school objects (fields: institutionName, institutionNumber,
         * ludusWebUrl — verified live; see docs/ludus-api.md). */
        public async Json.Array fetch_schools (GLib.Cancellable? cancellable = null)
            throws GLib.Error {
            var msg = new Soup.Message ("GET",
                LudusConfig.API_GATEWAY + LudusConfig.SCHOOLS_PATH);
            var bytes = yield session.send_and_read_async (msg, Priority.DEFAULT,
                                                           cancellable);
            if (msg.status_code != 200) {
                report (LudusEndpoints.Endpoint.SCHOOLS, msg, bytes);
                throw new LudusError.HTTP ("Schools request failed (HTTP %u)"
                    .printf (msg.status_code));
            }
            var root = parse (bytes);
            if (root == null || root.get_node_type () != Json.NodeType.ARRAY) {
                throw new LudusError.MALFORMED ("Unexpected schools response");
            }
            return root.get_array ();
        }

        /* Authenticated GET returning the parsed JSON root. */
        public async Json.Node get_json (LudusEndpoints.Endpoint operation, string path,
                                         GLib.Cancellable? cancellable = null)
            throws GLib.Error {
            var msg = new Soup.Message ("GET", LudusConfig.API_GATEWAY + path);
            attach_auth (msg);
            var bytes = yield session.send_and_read_async (msg, Priority.DEFAULT,
                                                           cancellable);
            if (msg.status_code != 200) {
                report (operation, msg, bytes);
                throw new LudusError.HTTP ("HTTP %u for %s".printf (msg.status_code, path));
            }
            var root = parse (bytes);
            if (root == null) {
                throw new LudusError.MALFORMED ("Empty/invalid JSON for %s".printf (path));
            }
            return root;
        }

        /* Authenticated POST (JSON body) returning the parsed JSON root. */
        public async Json.Node post_json (LudusEndpoints.Endpoint operation,
                                          string path, Json.Node body,
                                          GLib.Cancellable? cancellable = null)
            throws GLib.Error {
            var gen = new Json.Generator ();
            gen.root = body;
            string json = gen.to_data (null);
            var msg = new Soup.Message ("POST", LudusConfig.API_GATEWAY + path);
            attach_auth (msg);
            msg.set_request_body_from_bytes ("application/json; charset=UTF-8",
                                             new Bytes (json.data));
            var bytes = yield session.send_and_read_async (msg, Priority.DEFAULT,
                                                           cancellable);
            if (msg.status_code != 200) {
                report (operation, msg, bytes);
                throw new LudusError.HTTP ("HTTP %u for POST %s".printf (msg.status_code, path));
            }
            return parse (bytes);
        }

        /* Authenticated PUT (JSON body) returning the parsed JSON root. */
        public async Json.Node put_json (LudusEndpoints.Endpoint operation,
                                         string path, Json.Node body,
                                         GLib.Cancellable? cancellable = null)
            throws GLib.Error {
            var gen = new Json.Generator ();
            gen.root = body;
            string json = gen.to_data (null);
            var msg = new Soup.Message ("PUT", LudusConfig.API_GATEWAY + path);
            attach_auth (msg);
            msg.set_request_body_from_bytes ("application/json; charset=UTF-8",
                                             new Bytes (json.data));
            var bytes = yield session.send_and_read_async (msg, Priority.DEFAULT,
                                                           cancellable);
            if (msg.status_code != 200) {
                report (operation, msg, bytes);
                throw new LudusError.HTTP ("HTTP %u for PUT %s".printf (msg.status_code, path));
            }
            return parse (bytes);
        }

        /* Authenticated DELETE. */
        public async void delete (LudusEndpoints.Endpoint operation, string path,
                                  GLib.Cancellable? cancellable = null)
            throws GLib.Error {
            var msg = new Soup.Message ("DELETE", LudusConfig.API_GATEWAY + path);
            attach_auth (msg);
            yield session.send_and_read_async (msg, Priority.DEFAULT, cancellable);
            if (msg.status_code != 200) {
                report (operation, msg, null);
                throw new LudusError.HTTP ("HTTP %u for DELETE %s".printf (msg.status_code, path));
            }
        }

        public void abort () {
            session.abort ();
        }

        /* Attach the Bearer token (id_token) and institution scoping header. */
        private void attach_auth (Soup.Message msg) {
            if (bearer_token != "") {
                msg.request_headers.append ("Authorization", "Bearer " + bearer_token);
            }
            if (institution_number != "") {
                msg.request_headers.append ("InstitutionNumber", institution_number);
            }
        }

        /* Publish the failed exchange for the in-app error toast/dialog, like
         * UmsClient.report. Only called for server-produced errors. */
        private static void report (LudusEndpoints.Endpoint operation,
                                    Soup.Message msg, GLib.Bytes? bytes) {
            string operation_name = LudusEndpoints.describe (operation);
            ErrorReporter.get_default ().report (
                new ErrorDetails.from_message (msg, bytes, "", operation_name));
        }

        private static Json.Node? parse (GLib.Bytes bytes) throws GLib.Error {
            var parser = new Json.Parser ();
            parser.load_from_data ((string) bytes.get_data (), (ssize_t) bytes.get_size ());
            return parser.get_root ();
        }
    }
}
