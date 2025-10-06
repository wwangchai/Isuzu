/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 08-24-2025
 * @last modified by  : wara.wangchai
**/
({
    doInit : function(component, event, helper) {
        window.location = component.get("v.navigateURL");
    }
})