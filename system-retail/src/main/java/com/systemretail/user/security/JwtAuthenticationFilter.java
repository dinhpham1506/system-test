package com.systemretail.user.security;

import com.systemretail.common.config.JwtUtil;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.userdetails.UserDetails;
import org.springframework.security.web.authentication.WebAuthenticationDetailsSource;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;

import java.io.IOException;

@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {

    private final JwtUtil jwtUtil;
    private final CustomUserDetailsService userDetailsService;

    public JwtAuthenticationFilter(JwtUtil jwtUtil, CustomUserDetailsService userDetailsService) {
        this.jwtUtil = jwtUtil;
        this.userDetailsService = userDetailsService;
    }

    @Override
    protected void doFilterInternal(
            HttpServletRequest request,
            HttpServletResponse response,
            FilterChain filterChain
    ) throws ServletException, IOException {

        String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            filterChain.doFilter(request, response);
            return;
        }

        String token = authHeader.substring(7);
        String email = extractEmailFromToken(token);

        if (email == null) {
            filterChain.doFilter(request, response);
            return;
        }
        boolean notLoggedInYet = SecurityContextHolder.getContext().getAuthentication() == null;
        if (notLoggedInYet) {
            setUserToSecurityContext(request, token, email);
        }

        filterChain.doFilter(request, response);
    }

    private String extractEmailFromToken(String token) {
        try {
            return jwtUtil.extractUsername(token);
        } catch (Exception ex) {
            return null;
        }
    }

    private void setUserToSecurityContext(HttpServletRequest request, String token, String email) {
        UserDetails userDetails = userDetailsService.loadUserByUsername(email);
        boolean tokenValid = jwtUtil.validateToken(token, userDetails);

        if (!tokenValid) {
            return;
        }

        UsernamePasswordAuthenticationToken authentication =
                new UsernamePasswordAuthenticationToken(
                        userDetails,
                        null,
                        userDetails.getAuthorities()
                );

        authentication.setDetails(
                new WebAuthenticationDetailsSource().buildDetails(request)
        );

        SecurityContextHolder.getContext().setAuthentication(authentication);
    }
}
