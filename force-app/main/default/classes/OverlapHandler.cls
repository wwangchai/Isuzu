public class OverlapHandler {
    public static void checkOverlaps(List<ServiceAppointment> newRecords) {
        // Collect IDs for bulk query
        Set<Id> saIds = new Set<Id>();
        for (ServiceAppointment sa : newRecords) {
            if (sa.Id != null) {
                saIds.add(sa.Id);
            }
        }

        // Map ServiceAppointment → ServiceResource
        Map<Id, Id> saToResource = new Map<Id, Id>();
        for (AssignedResource ar : [
            SELECT ServiceAppointmentId, ServiceResourceId
            FROM AssignedResource
            WHERE ServiceAppointmentId IN :saIds
        ]) {
            saToResource.put(ar.ServiceAppointmentId, ar.ServiceResourceId);
        }

        for (ServiceAppointment sa : newRecords) {
            if (sa.SchedStartTime == null || sa.SchedEndTime == null) continue;

            Id resourceId;
            if (sa.Id != null && saToResource.containsKey(sa.Id)) {
                resourceId = saToResource.get(sa.Id);
            }

            if (resourceId == null) continue;

            // Query other Service Appointments for this resource
            List<ServiceAppointment> overlaps = [
                SELECT Id, Subject, SchedStartTime, SchedEndTime
                FROM ServiceAppointment
                WHERE Id != :sa.Id
                AND Id IN (
                    SELECT ServiceAppointmentId
                    FROM AssignedResource
                    WHERE ServiceResourceId = :resourceId
                )
                AND SchedStartTime < :sa.SchedEndTime
                AND SchedEndTime > :sa.SchedStartTime
                LIMIT 1
            ];

            if (!overlaps.isEmpty()) {
                sa.addError('This Service Appointment overlaps with another appointment for the same resource.');
            }
        }
    }
}