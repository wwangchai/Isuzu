({
    doInit : function(component, event, helper) {
        // This function runs when the component is first initialized
        helper.loadGoogleMaps(component);
    },

    handleSaveClick : function(component, event, helper) {
        // Called when the "Save" button is clicked
        helper.checkDistance(component);
    }
})