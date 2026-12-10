trigger ServiceSlaTrigger on Case (before insert, before update) {
    ServiceSla.apply(Trigger.new, Trigger.isUpdate ? Trigger.oldMap : null);
}
