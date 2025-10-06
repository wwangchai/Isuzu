public class MSSGatewayAccessToken {
    public Integer status;
    public String message;
    public TokenData data;
    
    public class TokenData {
        public String access_token;
        public String token_type;
        public Integer expires_in;
        public String refresh_token;
    }
    
    // Method to parse JSON string into TokenResponse object
    /*public static MSSGatewayAccessToken fromJson(String jsonString) {
        return (MSSGatewayAccessToken) JSON.deserialize(jsonString, MSSGatewayAccessToken.class);
    }*/
    
}