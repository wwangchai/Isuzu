<aura:application extends="force:slds">
    <aura:dependency resource="c:AddressMapComponent"/>
    
    <div class="slds-p-around_large">
        <div class="slds-text-heading_large slds-m-bottom_medium">
            Address Map Application
        </div>
        <div class="slds-text-body_regular slds-m-bottom_large">
            ระบบจัดการที่อยู่พร้อมแผนที่
        </div>
        
        <c:AddressMapComponent />
    </div>
</aura:application>