/* gamemode.vapi - bindings for gamemode
 *
 * Copyright 2025 Alice Mikhaylenko <alicem@gnome.org>
 *
 * This library is free software; you can redistribute it and/or
 * modify it under the terms of the GNU Lesser General Public
 * License as published by the Free Software Foundation; either
 * version 2.1 of the License, or (at your option) any later version.

 * This library is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
 * Lesser General Public License for more details.

 * You should have received a copy of the GNU Lesser General Public
 * License along with this library; if not, write to the Free Software
 * Foundation, Inc., 51 Franklin Street, Fifth Floor, Boston, MA 02110-1301  USA
 *
 * SPDX-License-Identifier: LGPL-2.1-or-later
 */

[CCode (cheader_filename = "gamemode_client.h", lower_case_cprefix = "gamemode_")]
namespace GameMode {
    public unowned string error_string ();

    public int request_start ();
    public int request_end ();
    public int query_status ();

    public int request_start_for (pid_t pid);
    public int request_end_for (pid_t pid);
    public int query_status_for (pid_t pid);
}
