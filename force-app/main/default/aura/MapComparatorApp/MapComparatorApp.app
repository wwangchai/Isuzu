<!-- 
  MapComparatorApp.app
  แอปพลิเคชันสำหรับแสดงผล Visualforce Page 'MapDisplayPage' โดยส่ง recordId เข้าไปแบบไดนามิก
-->
<aura:application extends="force:slds" implements="force:hasRecordId">
    
    <!-- 
      คำแนะนำ:
      ในการ Preview App นี้ คุณต้องใช้ ID ของ Work Order
      ให้คัดลอก ID จาก URL ของ Work Order record ที่ต้องการทดสอบ
      แล้วนำไปต่อท้าย URL ของหน้า Preview นี้
      ตัวอย่าง: /c/MapComparatorApp.app?recordId=YOUR_RECORD_ID
    -->
    
    <div class="slds-p-around_large">
        <lightning:card title="Original vs. Page 1">
            <div class="slds-p-around_none" style="height: 600px;">
                <!-- 
                  สร้าง URL สำหรับ iframe แบบไดนามิก
                  โดยเรียกใช้ Visualforce Page 'MapDisplayPage'
                -->
                <iframe src="{! '/apex/MapDisplayPage?id=' + v.recordId }" width="100%" height="100%" frameBorder="0"/>
            </div>
        </lightning:card>
    </div>

</aura:application>