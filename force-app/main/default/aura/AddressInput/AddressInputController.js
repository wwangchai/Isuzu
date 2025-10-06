/*
 * AddressInputController.js
 * Controller นี้จะทำงานเมื่อมีการกดปุ่มใน Component
 */
({
    // ฟังก์ชันนี้จะถูกเรียกเมื่อกดปุ่ม "เปิดหน้า Pin Map"
    openVfPage : function(component, event, helper) {
        // *** 중요 ***
        // กรุณาเปลี่ยน "YourVisualforcePageName" เป็นชื่อ Visualforce Page ของคุณ
        const vfPageName = 'GoogleMapAddressPage'; // <-- แก้ชื่อตรงนี้

        // ดึงค่าทั้งหมดจาก attributes ของ component
        const params = {
            'street'      : component.get("v.street"),
            'moo'         : component.get("v.moo"),
            'village'     : component.get("v.village"),
            'building'    : component.get("v.building"),
            'soi'         : component.get("v.soi"),
            'road'        : component.get("v.road"),
            'subdistrict' : component.get("v.subdistrict"),
            'district'    : component.get("v.district"),
            'province'    : component.get("v.province"),
            'zipcode'     : component.get("v.zipcode"),
            'addresstype' : component.get("v.addressType")
        };

        // สร้าง URL query string จาก object params
        // encodeURIComponent ใช้เพื่อเข้ารหัสค่าที่มีอักขระพิเศษ เช่น เว้นวรรค หรือภาษาไทย
        const queryString = Object.keys(params)
            .map(key => key + '=' + encodeURIComponent(params[key]))
            .join('&');

        // สร้าง URL สำหรับเปิด Visualforce Page
        const vfPageUrl = `/apex/${vfPageName}?${queryString}`;
        
        console.log('Opening URL: ' + vfPageUrl);

        // เปิด Visualforce Page ในแท็บใหม่
        window.open(vfPageUrl, '_blank');
    }
})