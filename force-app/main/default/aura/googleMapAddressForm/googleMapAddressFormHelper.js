({
    loadGoogleMaps: function(component) {
        var apiKey = "YOUR_API_KEY"; // !!! สำคัญ: ใส่ API Key ของคุณที่นี่ !!!
        
        // Check if script is already loaded
        if (!window.google) {
            // Create a callback function that the Google script can run once it's loaded
            window.initMapCallback = () => {
                console.log('Google Maps script loaded successfully.');
                this.initMap(component); // Call the original initMap helper
            };

            // Create the script tag
            const script = document.createElement('script');
            script.src = `https://maps.googleapis.com/maps/api/js?key=${apiKey}&libraries=geometry&callback=initMapCallback`;
            script.async = true;
            script.defer = true;
            document.head.appendChild(script);
        } else {
            // If already loaded, just initialize the map
            this.initMap(component);
        }
    },

    initMap : function(component) {
        var mapContainer = component.find("map").getElement();
        var latlng = new google.maps.LatLng(13.9047, 100.4305); // Default location

        var mapOptions = {
            zoom: 15,
            center: latlng
        };

        var map = new google.maps.Map(mapContainer, mapOptions);
        var marker = new google.maps.Marker({
            position: latlng,
            map: map,
            draggable: true
        });

        component.set('v.map', map);
        component.set('v.marker', marker);
        component.set('v.geocoder', new google.maps.Geocoder());
    },

    checkDistance : function(component) {
        // This function remains the same as before
        var helper = this;
        var address = component.get("v.address");
        var geocoder = component.get("v.geocoder");
        var marker = component.get("v.marker");

        var addressParts = [
            address.houseNumber, 'หมู่ ' + address.moo, address.village, 'ถนน' + address.street,
            'ซอย' + address.soi, 'ตำบล ' + address.tambon, 'อำเภอ ' + address.amphur,
            address.country, address.postalCode
        ];
        
        var fullAddress = addressParts.filter(part => part && part.trim()).join(', ');

        if (!fullAddress) {
            helper.showToast(component, "error", "กรุณากรอกข้อมูลที่อยู่ให้ครบถ้วน");
            return;
        }

        geocoder.geocode({ 'address': fullAddress }, function(results, status) {
            if (status === 'OK') {
                var addressLocation = results[0].geometry.location;
                var markerLocation = marker.getPosition();
                var distance = google.maps.geometry.spherical.computeDistanceBetween(markerLocation, addressLocation);
                
                if (distance > 500) {
                    let message = 'ตำแหน่งที่ปักหมุดและที่อยู่ห่างกันเกิน 500 เมตร (' + Math.round(distance) + ' เมตร)';
                    helper.showToast(component, "error", "ระยะห่างไม่ถูกต้อง", message);
                } else {
                    let message = 'ระยะห่าง ' + Math.round(distance) + ' เมตร ซึ่งอยู่ในเกณฑ์ที่กำหนด';
                    helper.showToast(component, "success", "ตำแหน่งถูกต้อง", message);
                }
            } else {
                helper.showToast(component, "error", "ไม่สามารถหาพิกัดได้", 'กรุณาตรวจสอบที่อยู่: ' + status);
            }
        });
    },

    showToast : function(component, type, title, message) {
        var notifLib = component.find('notifLib');
        notifLib.showToast({
            "variant": type,
            "title": title,
            "message": message
        });
    }
})