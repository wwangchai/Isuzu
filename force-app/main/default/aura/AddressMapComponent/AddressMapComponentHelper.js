({
    initializeComponent: function(component) {
        // Set default values
        component.set("v.showShipToDropdown", false);
        component.set("v.country", "ประเทศไทย");
        component.set("v.mapsLoaded", false);
        component.set("v.scriptsLoaded", false);
    },
    
    loadGoogleMapsScript: function(component) {
        var helper = this;
        
        // Check if script already loaded
        if (component.get("v.scriptsLoaded")) {
            return;
        }
        
        // Define callback function
        window.initGoogleMap = function() {
            console.log('Google Maps callback triggered');
            component.set("v.scriptsLoaded", true);
            helper.initializeMap(component);
        };
        
        // Check if Google Maps already loaded
        if (window.google && window.google.maps) {
            console.log('Google Maps already loaded');
            component.set("v.scriptsLoaded", true);
            helper.initializeMap(component);
            return;
        }
        
        // Create script element
        var script = document.createElement('script');
        script.type = 'text/javascript';
        script.async = true;
        script.defer = true;
        
        // *** ใส่ API KEY ของคุณที่นี่ ***
        script.src = 'https://maps.googleapis.com/maps/api/js?key=AIzaSyAMpKk4ym99-LeSrGlc9dC390d8Dl6GsT0&libraries=geometry&callback=initGoogleMap';
        
        // Add error handling
        script.onerror = function() {
            console.error('Failed to load Google Maps script');
            helper.showMapError(component, 'ไม่สามารถโหลด Google Maps Script ได้');
        };
        
        // Append script to document
        document.getElementsByTagName('head')[0].appendChild(script);
        
        console.log('Google Maps script loading started');
    },
    
    initializeMap: function(component) {
        var helper = this;
        
        try {
            console.log('Starting map initialization...');
            
            // Double check Google Maps is available
            if (!window.google || !window.google.maps) {
                console.error('Google Maps not available');
                setTimeout(function() {
                    helper.initializeMap(component);
                }, 1000);
                return;
            }
            
            // Get map container
            var mapElement = document.getElementById('map');
            if (!mapElement) {
                console.error('Map element not found');
                helper.showMapError(component, 'ไม่พบ element สำหรับแผนที่');
                return;
            }
            
            // Hide loading message
            var loadingElement = document.getElementById('mapLoading');
            if (loadingElement) {
                loadingElement.style.display = 'none';
            }
            
            // Initialize map - Bangkok coordinates
            var bangkokLat = 13.7563;
            var bangkokLng = 100.5018;
            
            var mapOptions = {
                zoom: 12,
                center: new google.maps.LatLng(bangkokLat, bangkokLng),
                mapTypeId: google.maps.MapTypeId.ROADMAP,
                mapTypeControl: true,
                zoomControl: true,
                streetViewControl: true,
                fullscreenControl: true,
                gestureHandling: 'greedy'
            };
            
            // Create map
            var map = new google.maps.Map(mapElement, mapOptions);
            
            // Wait for map to load
            google.maps.event.addListenerOnce(map, 'idle', function() {
                console.log('Map loaded successfully');
                
                // Create marker
                var marker = new google.maps.Marker({
                    position: new google.maps.LatLng(bangkokLat, bangkokLng),
                    map: map,
                    draggable: true,
                    animation: google.maps.Animation.DROP,
                    title: 'ลากเพื่อเปลี่ยนตำแหน่ง'
                });
                
                // Create geocoder
                var geocoder = new google.maps.Geocoder();
                
                // Store references
                component.set("v.map", map);
                component.set("v.marker", marker);
                component.set("v.geocoder", geocoder);
                component.set("v.mapsLoaded", true);
                
                // Add event listeners
                marker.addListener('dragend', function() {
                    var position = marker.getPosition();
                    console.log('Marker moved to:', position.lat(), position.lng());
                    
                    // Reverse geocode
                    geocoder.geocode({location: position}, function(results, status) {
                        if (status === 'OK' && results[0]) {
                            console.log('Address:', results[0].formatted_address);
                            helper.parseAddress(component, results[0]);
                        }
                    });
                });
                
                // Add click event to map
                map.addListener('click', function(event) {
                    marker.setPosition(event.latLng);
                    map.panTo(event.latLng);
                });
                
                helper.showToast('Success', 'แผนที่พร้อมใช้งานแล้ว', 'success');
            });
            
        } catch (error) {
            console.error('Error initializing map:', error);
            helper.showMapError(component, error.message);
        }
    },
    
    parseAddress: function(component, place) {
        // Parse Google's address components
        var addressComponents = place.address_components;
        var addressData = {};
        
        for (var i = 0; i < addressComponents.length; i++) {
            var comp = addressComponents[i];
            var types = comp.types;
            
            if (types.indexOf('street_number') !== -1) {
                addressData.streetNumber = comp.long_name;
            } else if (types.indexOf('route') !== -1) {
                addressData.route = comp.long_name;
            } else if (types.indexOf('sublocality_level_2') !== -1) {
                addressData.tambon = comp.long_name;
            } else if (types.indexOf('sublocality_level_1') !== -1) {
                addressData.amphur = comp.long_name;
            } else if (types.indexOf('administrative_area_level_1') !== -1) {
                addressData.province = comp.long_name;
            } else if (types.indexOf('postal_code') !== -1) {
                addressData.postalCode = comp.long_name;
            }
        }
        
        // Update form fields if user wants
        if (confirm('ต้องการใช้ที่อยู่จากตำแหน่งที่เลือกหรือไม่?')) {
            if (addressData.streetNumber) {
                component.set("v.address2", addressData.streetNumber);
            }
            if (addressData.route) {
                component.set("v.shipToName", addressData.route);
            }
            if (addressData.tambon) {
                component.set("v.tambon", addressData.tambon.replace('แขวง', '').replace('ตำบล', ''));
            }
            if (addressData.amphur) {
                component.set("v.amphur", addressData.amphur.replace('เขต', '').replace('อำเภอ', ''));
            }
            if (addressData.postalCode) {
                component.set("v.postalCode", addressData.postalCode);
            }
        }
    },
    
    validateAndCheckDistance: function(component) {
        var helper = this;
        
        try {
            // Validate required fields
            var requiredFields = ['address2', 'tambon', 'amphur'];
            var missingFields = [];
            
            for (var i = 0; i < requiredFields.length; i++) {
                var fieldValue = component.get("v." + requiredFields[i]);
                if (!fieldValue || fieldValue.trim() === '') {
                    missingFields.push(requiredFields[i]);
                }
            }
            
            if (missingFields.length > 0) {
                helper.showToast('Error', 'กรุณากรอกข้อมูลให้ครบถ้วน', 'error');
                return;
            }
            
            // Check if maps are loaded
            if (!component.get("v.mapsLoaded")) {
                helper.showToast('Error', 'แผนที่ยังไม่พร้อมใช้งาน', 'error');
                return;
            }
            
            // Build full address
            var addressParts = [];
            
            var address2 = component.get("v.address2");
            if (address2) addressParts.push(address2);
            
            var soi = component.get("v.soi");
            if (soi) addressParts.push('ซอย' + soi);
            
            var shipToName = component.get("v.shipToName");
            if (shipToName && !component.get("v.showShipToDropdown")) {
                addressParts.push('ถนน' + shipToName);
            }
            
            var tambon = component.get("v.tambon");
            if (tambon) addressParts.push('ตำบล' + tambon);
            
            var amphur = component.get("v.amphur");
            if (amphur) addressParts.push('อำเภอ' + amphur);
            
            var province = 'กรุงเทพมหานคร';
            addressParts.push(province);
            
            var postalCode = component.get("v.postalCode");
            if (postalCode) addressParts.push(postalCode);
            
            addressParts.push('ประเทศไทย');
            
            var fullAddress = addressParts.join(' ');
            console.log('Full address:', fullAddress);
            
            // Get map objects
            var marker = component.get("v.marker");
            var geocoder = component.get("v.geocoder");
            
            if (!marker || !geocoder) {
                helper.showToast('Error', 'แผนที่ยังไม่พร้อมใช้งาน', 'error');
                return;
            }
            
            // Show loading
            helper.showToast('Info', 'กำลังตรวจสอบระยะห่าง...', 'info');
            
            // Geocode the address
            geocoder.geocode({'address': fullAddress}, function(results, status) {
                if (status === 'OK') {
                    var addressLocation = results[0].geometry.location;
                    var markerLocation = marker.getPosition();
                    
                    // Calculate distance
                    var distance = google.maps.geometry.spherical.computeDistanceBetween(
                        markerLocation, 
                        addressLocation
                    );
                    
                    console.log('Distance:', distance, 'meters');
                    
                    // Check distance
                    if (distance > 500) {
                        helper.showToast(
                            'Warning', 
                            'ระยะห่างระหว่างที่อยู่และตำแหน่งที่ปักหมุด: ' + 
                            Math.round(distance) + ' เมตร (เกิน 500 เมตร)', 
                            'warning'
                        );
                        
                        // Ask user to confirm
                        if (confirm('ระยะห่างเกินกำหนด ต้องการบันทึกหรือไม่?')) {
                            helper.saveAddress(component);
                        }
                    } else {
                        helper.showToast(
                            'Success', 
                            'ตำแหน่งถูกต้อง (ระยะห่าง: ' + Math.round(distance) + ' เมตร)', 
                            'success'
                        );
                        helper.saveAddress(component);
                    }
                } else {
                    helper.showToast(
                        'Error', 
                        'ไม่สามารถหาพิกัดจากที่อยู่ได้: ' + status, 
                        'error'
                    );
                }
            });
            
        } catch (error) {
            console.error('Error in validation:', error);
            helper.showToast('Error', 'เกิดข้อผิดพลาด: ' + error.message, 'error');
        }
    },
    
    saveAddress: function(component) {
        console.log('Saving address...');
        
        // Get all data
        var addressData = {
            address2: component.get("v.address2"),
            address3: component.get("v.address3"),
            tambon: component.get("v.tambon"),
            postalCode: component.get("v.postalCode"),
            address4: component.get("v.address4"),
            shipToName: component.get("v.shipToName"),
            shipToSelect: component.get("v.shipToSelect"),
            amphur: component.get("v.amphur"),
            zoneName: component.get("v.zoneName"),
            soi: component.get("v.soi"),
            country: component.get("v.country"),
            addressType: component.get("v.addressType"),
            markerLat: null,
            markerLng: null
        };
        
        // Get marker position
        var marker = component.get("v.marker");
        if (marker) {
            var position = marker.getPosition();
            addressData.markerLat = position.lat();
            addressData.markerLng = position.lng();
        }
        
        console.log('Address data to save:', addressData);
        
        // TODO: Call Apex controller to save data
        this.showToast('Success', 'ข้อมูลพร้อมสำหรับการบันทึก', 'success');
    },
    
    showMapError: function(component, errorMessage) {
        var loadingElement = document.getElementById('mapLoading');
        if (loadingElement) {
            loadingElement.innerHTML = '<div style="color: red; padding: 20px; text-align: center;">' +
                '<p><strong>ไม่สามารถโหลดแผนที่ได้</strong></p>' +
                '<p>' + errorMessage + '</p>' +
                '<p>กรุณาตรวจสอบ:</p>' +
                '<ul style="text-align: left; display: inline-block; margin: 10px auto;">' +
                '<li>API Key ถูกต้องหรือไม่</li>' +
                '<li>API Key เปิดใช้งาน Maps JavaScript API แล้วหรือไม่</li>' +
                '<li>Remote Site Settings ตั้งค่าแล้วหรือไม่</li>' +
                '</ul></div>';
        }
    },
    
    showToast: function(title, message, type) {
        var toastEvent = $A.get("e.force:showToast");
        if (toastEvent) {
            toastEvent.setParams({
                title: title,
                message: message,
                type: type,
                mode: 'dismissible',
                duration: 5000
            });
            toastEvent.fire();
        } else {
            // Fallback
            console.log(type.toUpperCase() + ': ' + title + ' - ' + message);
        }
    }
})