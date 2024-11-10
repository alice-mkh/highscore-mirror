/*
 *  CRT-simple shader
 * 
 *  Copyright (C) 2011 DOLLS. Based on cgwg's CRT shader.
 *  ported and improved by DariusG @2023
 *  This program is free software; you can redistribute it and/or modify it
 *  under the terms of the GNU General Public License as published by the Free
 *  Software Foundation; either version 2 of the License, or (at your option)
 *  any later version.
 *
 *
 */

out float interlaceScale;

void hs_main() {
  if (u_sourceSize.y > 360.0)
    interlaceScale = 0.5;
  else
    interlaceScale = 1.0;

  v_texCoord *= vec2(1.0, interlaceScale) * 1.0001;
}