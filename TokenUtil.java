package com.haziri;
import java.security.MessageDigest;
import java.util.HexFormat;
public class TokenUtil {
 public static String hash(String token){
  try{return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(token.getBytes(java.nio.charset.StandardCharsets.UTF_8)));}
  catch(Exception e){throw new RuntimeException(e);}
 }
}