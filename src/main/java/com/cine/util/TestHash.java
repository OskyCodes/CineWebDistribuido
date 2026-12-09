package com.cine.util;

public class TestHash {
    public static void main(String[] args) {
        System.out.println("cslim123 -> " + PasswordUtil.sha256("cslim123"));
        System.out.println("apolvo123 -> " + PasswordUtil.sha256("apolvo123"));
        System.out.println("jgabriel123 -> " + PasswordUtil.sha256("jgabriel123"));
        System.out.println("rsalinas123 -> " + PasswordUtil.sha256("rsalinas123"));
        System.out.println("selenaq123 -> " + PasswordUtil.sha256("selenaq123"));
        System.out.println("memotoro123 -> " + PasswordUtil.sha256("memotoro123"));
        System.out.println("alexf123 -> " + PasswordUtil.sha256("alexf123"));
        System.out.println("chente123 -> " + PasswordUtil.sha256("chente123"));
        System.out.println("bgates123 -> " + PasswordUtil.sha256("bgates123"));
        System.out.println("thalia123 -> " + PasswordUtil.sha256("thalia123"));
    }
}
