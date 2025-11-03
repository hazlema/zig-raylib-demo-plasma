#version 330

in vec2 fragTexCoord;
in vec4 fragColor;

uniform float time;
uniform vec2 resolution;

out vec4 finalColor;

void main() {
    // Use gl_FragCoord to get actual screen pixel coordinates like Shadertoy
    vec2 fragCoord = gl_FragCoord.xy;

    // Replicate Shadertoy coordinate system exactly
    vec2 p = -1.0 + 2.0 * fragCoord.xy / resolution.xy;

    // 3x faster animation - was 0.05, now 0.15
    float t = time * 0.50;

    // main code, *original shader by: 'Plasma' by Viktor Korsun (2011)
    float x = p.x;
    float y = p.y;
    float mov0 = x+y+cos(sin(t)*2.0)*100.+sin(x/100.)*1000.;
    float mov1 = y / 0.9 +  t;
    float mov2 = x / 0.2;
    float c1 = abs(sin(mov1+t)/2.+mov2/2.-mov1-mov2+t);
    float c2 = abs(sin(c1+sin(mov0/1000.+t)+sin(y/40.+t)+sin((x+y)/100.)*3.));
    float c3 = abs(sin(c2+cos(mov1+mov2+c2)+cos(mov2)+sin(x/1000.)));
    
    // Apply multiple smoothing passes to eliminate flickering
    vec3 color = vec3(c1, c2, c3);
    color = smoothstep(0.0, 1.0, color);
    color = mix(color, smoothstep(0.5, 0.9, color), 0.5); // Extra smoothing
    
    // Create dark blue/purple palette (no whites/yellows)
    // Map the plasma values to deep blues and purples
    vec3 darkBlue = vec3(0.0, 0.1, 0.3);    // Deep blue base
    vec3 purple = vec3(0.3, 0.0, 0.5);      // Rich purple
    vec3 deepPurple = vec3(0.15, 0.0, 0.3); // Darker purple
    
    // Blend between the colors based on plasma values
    vec3 finalPlasma;
    if (color.r < 0.33) {
        finalPlasma = mix(darkBlue, deepPurple, color.r / 0.33);
    } else if (color.r < 0.66) {
        finalPlasma = mix(deepPurple, purple, (color.r - 0.33) / 0.33);
    } else {
        finalPlasma = mix(purple, darkBlue, (color.r - 0.66) / 0.34);
    }
    
    // Add some variation from the other color channels
    finalPlasma *= 0.8 + color.g * 0.4; // Use green channel for brightness variation
    
    // Keep it dark for text visibility
    finalPlasma *= 0.3;
    
    finalColor = vec4(finalPlasma, 1.0);
}