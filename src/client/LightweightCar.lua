-- Client-only display mesh substitute. No per-piece replication.
return function(teamColor)
    local car=Instance.new("Model")
    car.Name="Lightweight"
    local team={color=teamColor}
    local function piece(parent,name,size,cf,color,shape)
        local p=Instance.new("Part"); p.Name=name; p.Size=size; p.CFrame=cf; p.Anchored=true
        p.CanCollide=false; p.CanTouch=false; p.CanQuery=false; p.Material=Enum.Material.SmoothPlastic
        p.Color=color; if shape then p.Shape=shape end; p.Parent=parent
        return p
    end
    -- Lightweight silhouette for clients without EditableMesh permissions.
    local ink=Color3.fromRGB(25,29,41)
    local pearl=Color3.fromRGB(224,231,243)
    local function trim(name,w,h,l,x,y,z,color,pitch,yaw,shape)
        return piece(car,name,Vector3.new(w,h,l),CFrame.new(x,y,z)*CFrame.Angles(pitch or 0,yaw or 0,0),color,shape)
    end
    local ball=Enum.PartType.Ball
    trim("Floor",5.4,.16,10,0,-1.49,0,ink)
    trim("Tub",2.1,1.55,11,0,-.64,-.35,pearl,nil,nil,ball)
    trim("Nose",1.1,.59,6.6,0,-.62,-5.86,team.color,-.16)
    trim("Intake",1.3,2.5,6,0,.06,2.7,team.color,.18,nil,ball)
    trim("Cockpit",1.62,.72,2.65,0,.06,-.55,ink,nil,nil,ball)
    trim("Helmet",.96,1,1,0,.52,-.3,pearl,nil,nil,ball)
    trim("Visor",.96,.35,.7,0,.6,-.54,ink,nil,nil,ball)
    trim("Halo",1.8,.11,.16,0,.78,-1.65,ink)
    trim("Pillar",.1,.99,.12,0,.32,-1.77,ink,-.28)
    trim("FrontWing",6.9,.14,1.8,0,-1.52,-8.8,ink)
    trim("Flap",6.8,.14,.8,0,-1.21,-8.34,team.color,-.25)
    trim("RearWing",5.25,.19,1.46,0,1.31,9,team.color,-.19)
    trim("Beam",5.25,.15,1.1,0,.84,8.94,ink)
    for _,side in ipairs({-1,1}) do
        trim("HaloRail",.13,.14,2.18,side*.86,.75,-.62,ink)
        trim("Pod",2.1,1.46,7.8,side*1.68,-.64,1.16,team.color,nil,side*.09,ball)
        trim("Inlet",1.41,.68,.3,side*1.68,-.5,-1.98,ink,nil,nil,ball)
        trim("Endplate",.12,.84,1.87,side*3.42,-1.13,-8.8,pearl)
        trim("Fin",.12,1.12,1.5,side*2.61,1.03,8.99,pearl)
        trim("Support",.16,2.32,.45,side*.66,-.18,8.64,ink)
        for _,z in ipairs({-6.37,6.38}) do
            local w=z<0 and 1.17 or 1.41
            local x=side*(3.54-w/2)
            trim("Tyre",w,2.54,2.54,x,-.43,z,Color3.fromRGB(32,32,36),0,0,Enum.PartType.Cylinder)
            trim("Rim",.07,1.66,1.66,side*3.54,-.43,z,ink,0,0,Enum.PartType.Cylinder)
            trim("Hub",.08,.38,.38,side*3.58,-.43,z,pearl,0,0,Enum.PartType.Cylinder)
            for _,angle in ipairs({-.43,.43}) do
                trim("Wishbone",3.26,.11,.17,side*1.47,-.46,z+side*angle*1.44,ink,0,angle)
            end
        end
    end
    car.WorldPivot=CFrame.identity
    return car
end
