({
    doInit: function(component, event, helper) {
        console.log('Component initialized');
        helper.initializeComponent(component);
        
        // Load Google Maps dynamically
        helper.loadGoogleMapsScript(component);
    },
    
    toggleShipToSection: function(component, event, helper) {
        var addressType = component.get("v.addressType");
        var showDropdown = (addressType === 'Shipping_Address');
        component.set("v.showShipToDropdown", showDropdown);
    },
    
    checkDistance: function(component, event, helper) {
        helper.validateAndCheckDistance(component);
    }
})