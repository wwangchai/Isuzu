public class AssignLeadComparator implements Comparator<AssignLeadUser>  {

    public Integer compare(AssignLeadUser u1, AssignLeadUser u2) {
        Integer returnValue = 0;

        if (u1.leadCurrentCapacity != u2.leadCurrentCapacity) {
            if (u1.leadCurrentCapacity > u2.leadCurrentCapacity) {
                return returnValue = 1;
            } else if (u1.leadCurrentCapacity < u2.leadCurrentCapacity) {
                return returnValue = -1;
            }
        }

        if (u1.lastAssignedDatetime != u2.lastAssignedDatetime) {
            if (u1.lastAssignedDatetime > u2.lastAssignedDatetime) {
                return returnValue = 1;
            } else if (u1.lastAssignedDatetime < u2.lastAssignedDatetime) {
                return returnValue = -1;
            }
        }

        if (u1.leadSequence < u2.leadSequence) {
            return returnValue = -1;
        } else if (u1.leadSequence > u2.leadSequence) {
            returnValue = 1;
        }

        return returnValue;
    }
}