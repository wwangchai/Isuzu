public class COUploadDocumentResponseWrapper {
    public String status_code;
    public String message_status;
    public FileInfo files;
    public String file_link;
    public String application_link;
    
    public class FileInfo {
        public String file_name;
        public String file_type;
        public String category_code;
        public String document_code;
        public String document_id;
    }
}