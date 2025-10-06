global class COCreateWOResponseWrapper {
    public ResponseItem account;
    public ResponseItem address;
    public ResponseItem application;
    public ResponseItem wo;

    public class ResponseItem {
        public String id;
        public Boolean success;
        public String errors;
    }
}