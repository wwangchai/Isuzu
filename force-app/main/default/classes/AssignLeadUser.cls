public class AssignLeadUser {
    public Id userId {get; set;}
    public String userName {get; set;}
    public Decimal leadCurrentCapacity {get; set;}
    public Decimal leadMaxCapacity {get; set;}
    public Decimal leadSequence {get; set;}
    public Datetime lastAssignedDatetime {get; set;}

    public AssignLeadUser(Id userId, Decimal current, Decimal max, Datetime assignedDate, Decimal sequence, String userName) {
        this.userId = userId;
        this.leadCurrentCapacity = current;
        this.leadMaxCapacity = max;
        this.lastAssignedDatetime = assignedDate;
        this.leadSequence = sequence;
        this.userName = userName;
    }
}