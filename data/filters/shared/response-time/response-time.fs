/*
    Response Time
    Based on the response time function from Harlequin's Game Boy and LCD shaders
 
    This program is free software; you can redistribute it and/or modify it
    under the terms of the GNU General Public License as published by the Free
    Software Foundation; either version 2 of the License, or (at your option)
    any later version.
*/

uniform float ResponseTime; // 0.333, goes from 0.0 to 0.777

// Frame sampling definitions
#define curr_rgb  texture(u_source,   v_texCoord).rgb
#define prev0_rgb texture(u_history1, v_texCoord).rgb
#define prev1_rgb texture(u_history2, v_texCoord).rgb
#define prev2_rgb texture(u_history3, v_texCoord).rgb
#define prev3_rgb texture(u_history4, v_texCoord).rgb
#define prev4_rgb texture(u_history5, v_texCoord).rgb
#define prev5_rgb texture(u_history6, v_texCoord).rgb
#define prev6_rgb texture(u_history7, v_texCoord).rgb

vec4 hs_main()
{
    // Sample color from the current and previous frames, apply response time modifier
    // Response time effect implmented through an exponential dropoff algorithm
    vec3 input_rgb = curr_rgb;
    input_rgb += (prev0_rgb - input_rgb) * ResponseTime;
    input_rgb += (prev1_rgb - input_rgb) * pow(ResponseTime, 2.0);
    input_rgb += (prev2_rgb - input_rgb) * pow(ResponseTime, 3.0);
    input_rgb += (prev3_rgb - input_rgb) * pow(ResponseTime, 4.0);
    input_rgb += (prev4_rgb - input_rgb) * pow(ResponseTime, 5.0);
    input_rgb += (prev5_rgb - input_rgb) * pow(ResponseTime, 6.0);
    input_rgb += (prev6_rgb - input_rgb) * pow(ResponseTime, 7.0);

    return vec4(input_rgb, 0.0);
}
