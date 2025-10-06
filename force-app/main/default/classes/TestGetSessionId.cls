public class TestGetSessionId {
    
    public String mySessionId {get; set;}
    
    public TestGetSessionId() {
        mySessionId = UserInfo.getSessionId();
    }
    
}