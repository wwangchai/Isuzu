/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-22-2025
 * @last modified by  : wara.wangchai
**/
public with sharing class AesEncryptionUtil {

    // Replace this with your actual 256-bit key (32 characters)
    // private static final String KEY_STRING = 'Kyh0KM65QcDbU7Zo';
    // private static final String KEY_STRING = 'nP5WqV1ntXFFVKbOVhYJo2ehwFjxH7mL';
    private static final String KEY_STRING = MSS_Encryption__c.getOrgDefaults().Key__c;
    // Fixed IV (must be exactly 16 characters for AES)
    // private static final String IV_STRING = 'PqzTare9uzpgzl8R';
    private static final String IV_STRING = MSS_Encryption__c.getOrgDefaults().IV__c;

    public static String encrypt(String plainText) {
        if (String.isBlank(plainText)) return '';
        /*Blob key = Blob.valueOf(KEY_STRING);
        // Blob key = Crypto.generateAesKey(256); // 32-byte key
        Blob iv = Blob.valueOf(IV_STRING);
        Blob data = Blob.valueOf(plainText);

        // Use AES256 (CBC mode with PKCS5Padding by default)
        Blob encryptedBlob = Crypto.encrypt('AES256', key, iv, data);

        // Return as Base64
        return EncodingUtil.base64Encode(encryptedBlob);*/
        String keyStr = KEY_STRING;
        String ivStr = IV_STRING;
    
        // สำหรับ unit test: กำหนดค่า key/iv เอง
        if (Test.isRunningTest()) {
            keyStr = '12345678901234567890123456789012'; // 32 chars
            ivStr  = '1234567890123456';                 // 16 chars
        }
    
        Blob key = Blob.valueOf(keyStr);
        Blob iv = Blob.valueOf(ivStr);
        Blob data = Blob.valueOf(plainText);
    
        Blob encryptedBlob = Crypto.encrypt('AES256', key, iv, data);
        return EncodingUtil.base64Encode(encryptedBlob);
    }

    // NEW: Decrypt Base64 ciphertext produced by encrypt()
    public static String decrypt(String base64CipherText) {
        if (String.isBlank(base64CipherText)) return '';
        try {
            /*Blob key = Blob.valueOf(KEY_STRING);
            Blob iv = Blob.valueOf(IV_STRING);
            Blob cipherB64 = EncodingUtil.base64Decode(base64CipherText);

            Blob plainBlob = Crypto.decrypt('AES256', key, iv, cipherB64);
            return plainBlob.toString(); // UTF-8*/
            String keyStr = KEY_STRING;
            String ivStr = IV_STRING;
        
            if (Test.isRunningTest()) {
                keyStr = '12345678901234567890123456789012'; 
                ivStr  = '1234567890123456';                 
            }
        
            Blob key = Blob.valueOf(keyStr);
            Blob iv = Blob.valueOf(ivStr);
            Blob cipherB64 = EncodingUtil.base64Decode(base64CipherText);
        
            Blob plainBlob = Crypto.decrypt('AES256', key, iv, cipherB64);
            return plainBlob.toString();
        } catch (Exception e) {
            // Optionally throw a custom exception or return null
            throw new AuraHandledException('Decryption failed: ' + e.getMessage());
        }
    }    
    
}