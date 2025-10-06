/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-01-2025
 * @last modified by  : wara.wangchai
**/
public class COUploadDocumentRequestWrapper {
    public String application_source;
    // public String mss_application_ref;
    public String application_ref;
    public String applicant_type;
    public String applicant_ref;
    public String mss_applicant_ref;
    public String id_no;
    public String guarantor_no;
    public String applicant_name;
    public String applicant_middle_name;
    public String applicant_last_name;
    public String name_of_user;
    public String last_name_of_user;
    public String user_email;
    public String role;
    public String region;
    // public String branch;
    public FilesWrapper files;
    public String from_system;

    public class FilesWrapper {
        public String file_name;
        public String file_type;
        public String category_code;
        public String document_code;
        public String document_id;
        public String file_data;
        public String action;
    }
}