trigger PreventOverlapOnSA on ServiceAppointment (before insert, before update) {
    OverlapHandler.checkOverlaps(Trigger.new);
}