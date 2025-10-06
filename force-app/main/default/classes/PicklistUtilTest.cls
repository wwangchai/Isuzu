/**
 * @description       : 
 * @author            : wara.wangchai
 * @group             : 
 * @last modified on  : 09-08-2025
 * @last modified by  : wara.wangchai
**/
@isTest
public with sharing class PicklistUtilTest {

    public static testMethod void testPicklistUtil() {
        String picklistLabel = PicklistUtil.getPicklistLabel('Account', 'Type', 'Customer');
    }

}