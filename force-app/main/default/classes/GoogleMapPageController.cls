public class GoogleMapPageController {
    
    public Address__c address { get; set; }
    public String selectedZone { get; set; }
    public List<SelectOption> zoneOptions { get; set; }
    public String parentId { get; set; }
    public String parentType { get; set; }
    public String selectedAddress { get; set; } // Now a String to hold the selected value
    public String searchAddress {get; set;}

    public List<SelectOption> searchResults { get; set; } // Change type to List<SelectOption>
    
    public String selectedShipToId { get; set; }  // Declare selectedShipToId
    public List<SelectOption> shipToOptions { get; set; }

  /*  public void fetchShipToOptions() {
        shipToOptions = new List<SelectOption>();
        List<Ship_To__c> shipTos = [SELECT Id, Name, ShipTo_Latitude__c, ShipTo_Longtitude__c FROM Ship_To__c ORDER BY Name ASC];
        String shipToName = address.ShipToName__c != null ? address.ShipToName__c : '----- Select  -----';
        shipToOptions.add(new SelectOption('', shipToName));  // Default empty option
    
        for (Ship_To__c shipTo : shipTos) {
            shipToOptions.add(new SelectOption(shipTo.Id, shipTo.Name));
        }
    }


    public void handleShipToChange() {
        if (!String.isEmpty(selectedShipToId)) {
            Ship_To__c selectedShipTo = [SELECT Name, ShipTo_Latitude__c, ShipTo_Longtitude__c,ShipTo_Location__c,Province__c,Address1__c,Address2__c,Address3__c FROM Ship_To__c WHERE Id = :selectedShipToId LIMIT 1]; // add shipto lookup july 2025
            address.ShipToName__c = selectedShipTo.Name;
            address.ShipToName_Lookup__c = selectedShipTo.Id;
            address.Name = selectedShipTo.Name;
            address.Geo_Address__Latitude__s = selectedShipTo.ShipTo_Latitude__c;
            address.Geo_Address__Longitude__s = selectedShipTo.ShipTo_Longtitude__c;
            address.Street__c = selectedShipTo.Address1__c;
            address.Address2__c = selectedShipTo.Address2__c;
            address.Address3__c = selectedShipTo.Address3__c;
            address.Province__c = selectedShipTo.Province__c;
        }
    }


    private ApexPages.StandardController standardController;

      // This constructor is modified to use Address__c standard controller
 /*       public EditAddressController(ApexPages.StandardController controller) {
        this.standardController = controller;
        List<String> fields = new List<String>{'Id', 'AddressType__c', 'Zone__c', 'Postal_Code__c', 'Country__c', 'Province__c', 'Amphur__c', 'Tambon__c', 'Lead__c', 'Account__c', 'Project__c', 'Contact__c', 'Address2__c', 'ShipToName__c','Address3__c','Address4__c','Geo_Address__Latitude__s','Geo_Address__Longitude__s'};
        controller.addFields(fields); // Ensure all potentially accessed fields are queried
        address = (Address__c)controller.getRecord(); 
        fetchZones();
    }*/
     
    // Constructor using StandardController
   /* public EditAddressController(ApexPages.StandardController stdController) {
        this.address = fetchAddressWithFields((Id)stdController.getId());
        initialize();
    }
    
    // Optional: Constructor directly using an Address__c object for easier testing
    public EditAddressController(Address__c existingAddress) {
        this.address = existingAddress != null ? fetchAddressWithFields(existingAddress.Id) : new Address__c();
        initialize();
    }
    
    // Method to fetch all fields for a given Address__c record by ID
    private Address__c fetchAddressWithFields(Id addressId) {
        if (addressId == null) return new Address__c(); // Return a new instance if ID is null
        return [
            SELECT Id, AddressType__c, Zone__c, Postal_Code__c, Country__c, Province__c, Amphur__c, Tambon__c, 
                   Lead__c, Account__c, Project__c, Contact__c, Address2__c, ShipToName__c, Address3__c, 
                   Address4__c, Geo_Address__Latitude__s, Geo_Address__Longitude__s, ZoneName__c, ZoneCode__c,Location_URL__c
            FROM Address__c
            WHERE Id = :addressId
        ];
    }

    // Common initialization tasks
    private void initialize() {
        fetchZones();
        fetchShipToOptions();
        // any other initialization tasks
    }

     public EditAddressController() {
            address = new Address__c();
            fetchZones();
            fetchShipToOptions();
        }

    public PageReference saveAddress() {
        try {
            address.Zone__c = selectedZone;
            
            if (address.AddressType__c == 'Tax_invoice_address' && checkForExistingTaxInvoiceAddress(address.Account__c)) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'ไม่สามารถบันทึกได้ Account นี้มีที่อยู่ในการออกใบกำกับภาษีแล้วกรุณาแก้ไขที่อยู่ในการออกใบกำกับภาษีเดิม'));
                return null;
            }

            update address;
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Address saved successfully.'));
            return null;
        } catch (Exception e) {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error saving address: ' + e.getMessage()));
            return null;
        }
    }
    
    public static Boolean checkForExistingTaxInvoiceAddress(Id accountId) {
        Integer existingCount = [SELECT COUNT() FROM Address__c WHERE Account__c = :accountId AND AddressType__c = 'Tax_invoice_address'];
        return existingCount > 0;
    }

    public void fetchZones() {
        zoneOptions = new List<SelectOption>();
        zoneOptions.add(new SelectOption('', 'None'));
        List<Zone__c> zones = [SELECT Id, Name FROM Zone__c];
        for (Zone__c zone : zones) {
            zoneOptions.add(new SelectOption(zone.Id, zone.Name));
        }
    }


    public List<SObject> searchRecords(String searchString) {
        searchString = String.escapeSingleQuotes(searchString);
        String query = 'SELECT id, Full_Address__c FROM Tambon__c WHERE Full_Address__c LIKE \'%' + searchString + '%\' LIMIT 100';
        return Database.query(query);
    }

    public void searchPostalCode() {
        String postalCode = address.Postal_Code__c;
        List<SObject> result = searchRecords(postalCode);
        searchResults = new List<SelectOption>(); // Initialize the list
        if (result != null && !result.isEmpty()) {
            searchResults.add(new SelectOption('', '-- Please Select --'));  // Placeholder for forcing a selection
            for (SObject record : result) {
                String fullAddress = (String) record.get('Full_Address__c');
                searchResults.add(new SelectOption(fullAddress, fullAddress));
            }
            selectedAddress = ''; // Initialize to a non-matching value
        } else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No address found for the provided postal code.'));
        }
    }



         // Update the handleSelectionChange method to accept the selected value
       public void handleSelectionChange() {
        if (!String.isBlank(selectedAddress)) { // Now directly using the selectedAddress String
            String[] addressParts = selectedAddress.split(' '); 
    
            if (addressParts.size() >= 5) {
                address.Country__c = addressParts[4];
                address.Province__c = addressParts[3];
                address.Amphur__c = addressParts[2];
                address.Tambon__c = addressParts[1];
                address.Postal_Code__c = addressParts[0];
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.WARNING, 'The selected address may be incomplete.'));
            }
        }
    }
    

    
    public ApexPages.PageReference getCurrentPage() {
      return ApexPages.currentPage();
  }
    
        
     public void upgeo() {
            try {
                Google_Map_Key__mdt metadataRecord = [SELECT API_Key__c FROM Google_Map_Key__mdt LIMIT 1];
                String googlekey = metadataRecord.API_Key__c;
                String geoAddress = address.Geo_Address__Latitude__s + ',' + address.Geo_Address__Longitude__s;
       
                System.debug('Debugging  geoAddress construction:');
                System.debug('geoAddress is : ' + geoAddress);  
                System.debug('Latitude before callout: ' + address.Geo_Address__Latitude__s);
       System.debug('Longitude before callout: ' + address.Geo_Address__Longitude__s);
    
                
                Http http = new Http();
                HttpRequest request = new HttpRequest();
                request.setEndpoint('https://maps.googleapis.com/maps/api/geocode/json?latlng=' + geoAddress + '&key=' + googlekey + '&language=th');
                request.setMethod('GET');
    
                HttpResponse response = http.send(request);
                // Handle the response as per your existing logic
                System.debug('Response from Google Maps Geocoding API: ' + response.getBody());
    
              // Parse the response and update Address__c fields
              if (response.getStatusCode() == 200) {
                    Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                    if (jsonResponse.containsKey('results') && !((List<Object>)jsonResponse.get('results')).isEmpty()) {
                        Map<String, Object> firstResult = (Map<String, Object>) ((List<Object>) jsonResponse.get('results')).get(0);
                        List<Object> addressComponents = (List<Object>) firstResult.get('address_components');
                        
                        for (Object component : addressComponents) {
                            Map<String, Object> componentMap = (Map<String, Object>) component;
                            List<Object> typesObjectList = (List<Object>) componentMap.get('types');
                            List<String> types = new List<String>();
                            for (Object type : typesObjectList) {
                                types.add(String.valueOf(type)); // Convert each type to String and add to the list
                            }
                            
   							// Your existing logic to update address fields based on types
                            if (types.contains('country')) {
                                address.Country__c = (String) componentMap.get('long_name');
                            } else if (types.contains('administrative_area_level_1')) {
                                address.Province__c = (String) componentMap.get('long_name');
                            } else if (types.contains('sublocality_level_1') || types.contains('administrative_area_level_2')) {
                                address.Amphur__c = (String) componentMap.get('long_name');
                            } else if (types.contains('sublocality_level_2') || types.contains('locality')) {
                                address.Tambon__c = (String) componentMap.get('long_name');
                            } else if (types.contains('postal_code')) {
                                address.Postal_Code__c = (String) componentMap.get('long_name');
                            }
                            // Add more conditions as needed
                        }
                        
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Address updated successfully with geolocation data.'));
                    } else {
                        ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'No results found for the provided geolocation.'));
                    }
                } else {
                    ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Geocoding request failed with status code: ' + response.getStatusCode()));
                }

            } catch (Exception e) {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Error during geolocation update: ' + e.getMessage()));
            }
        }
    
      public void searchaddressLocation() {
         Google_Map_Key__mdt metadataRecord = [SELECT API_Key__c FROM Google_Map_Key__mdt LIMIT 1];
       
        String googlekey = metadataRecord.API_Key__c;
        
        String LocaAddress =  searchAddress;
         
       
        
       	System.debug('Full address value: ' + LocaAddress);
       
        Http http = new Http();
        
        HttpRequest request = new HttpRequest();
        request.setEndpoint('https://maps.googleapis.com/maps/api/geocode/json?address=' +enCodingUtil.urlEncode(LocaAddress, 'UTF-8')  + '&key=' + googlekey);
        request.setMethod('GET');
    
        HttpResponse response = http.send(request);
         
    
        // Parse the response and update Address__c fields
        if (response.getStatusCode() == 200) {
            Map<String, Object> jsonResponse = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
            if (jsonResponse.containsKey('results') && !((List<Object>)jsonResponse.get('results')).isEmpty()) {
                Map<String, Object> location = (Map<String, Object>) ((Map<String, Object>)((List<Object>)jsonResponse.get('results'))[0]).get('geometry');
                Map<String, Object> coordinates = (Map<String, Object>) location.get('location');
                
                    // Check if latitude and longitude are within valid ranges
                    Decimal latitude = (Decimal)coordinates.get('lat');
                    Decimal longitude = (Decimal)coordinates.get('lng');
                
                    if (latitude >= -90 && latitude <= 90 && longitude >= -180 && longitude <= 180) {
                        
                            address.Geo_Address__Latitude__s = latitude;
                            address.Geo_Address__Longitude__s = longitude;
                        system.debug('Address__c for geo is : '+ address.Geo_Address__Latitude__s + ' and '+ address.Geo_Address__Longitude__s);
                    }
    
                //update address;
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.INFO, 'Geocode found and updated successfully for address.'));
            } else {
                ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Failed to find geocode for address.'));
            }
        }  else {
            ApexPages.addMessage(new ApexPages.Message(ApexPages.Severity.ERROR, 'Failed to call Google Maps API for  address. HTTP Status Code: ' + response.getStatusCode()));
        }
        

        system.debug('Address__c for update is : '+ address);

      }
    
         // Method to parse the SOAP response and extract the 'message' field
    private void parseSoapResponse(String soapResponse) {
        Dom.Document doc = new Dom.Document();
        doc.load(soapResponse);

        // Find the node containing the result
        Dom.XmlNode resultNode = doc.getRootElement()
            .getChildElement('Body', 'http://schemas.xmlsoap.org/soap/envelope/')
            .getChildElement('APICheckZoneTMSResponse', 'http://tempuri.org/')
            .getChildElement('APICheckZoneTMSResult', 'http://tempuri.org/');

        // Get the result as a string
        String resultJsonString = resultNode.getText();

        // Parse the JSON string to extract the 'code' and 'message' fields
        Map<String, Object> resultJson = (Map<String, Object>) JSON.deserializeUntyped(resultJsonString);
        String code = (String) resultJson.get('code');
        String message = (String) resultJson.get('message');
    
        // Assign the extracted values to the appropriate fields
        address.ZoneCode__c = code;
        address.ZoneName__c = message;
    }
    
    public void getZoneName() {
    // Construct the SOAP request with latitude and longitude
    String soapRequest = '<?xml version="1.0" encoding="utf-8"?>' +
                         '<soap:Envelope xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xmlns:xsd="http://www.w3.org/2001/XMLSchema" xmlns:soap="http://schemas.xmlsoap.org/soap/envelope/">' +
                         '  <soap:Body>' +
                         '    <APICheckZoneTMS xmlns="http://tempuri.org/">' +
                         '      <objData>' +
                         '        <reference>12345</reference>' +
                         '        <latitude>' + address.Geo_Address__Latitude__s + '</latitude>' +
                         '        <longitude>' + address.Geo_Address__Longitude__s + '</longitude>' +
                         '      </objData>' +
                         '    </APICheckZoneTMS>' +
                         '  </soap:Body>' +
                         '</soap:Envelope>';

    // Make the SOAP API call
    String endpoint = 'https://tms.takproducts.co.th/WebAPIs/WebAPIs.asmx';
    HttpRequest request = new HttpRequest();
    request.setEndpoint(endpoint);
    request.setMethod('POST');
    request.setHeader('Content-Type', 'text/xml; charset=utf-8');
    request.setHeader('SOAPAction', 'http://tempuri.org/APICheckZoneTMS');
    request.setBody(soapRequest);

    Http http = new Http();
    HttpResponse response = http.send(request);
    String responseBody = response.getBody();
        
    parseSoapResponse(responseBody);

	} */

}