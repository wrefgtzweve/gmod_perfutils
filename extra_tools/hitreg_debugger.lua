-- Requires P2P and developer 1!

local bulletColor = SERVER and Color( 3, 169, 244, 100 ) or Color( 222, 169, 9, 100 )
local missColor = SERVER and Color( 137, 222, 255, 100 ) or Color( 255, 222, 102, 100 )
local hitboxColor = SERVER and Color( 3, 169, 244, 25 ) or Color( 222, 169, 9, 25 )
local hitHitboxColor = SERVER and Color( 255, 60, 60, 10 ) or Color( 255, 140, 0, 10 )

local DURATION = 10
local SEARCH_PAD = Vector( 48, 48, 48 )

local ignoredClasses = {
    viewmodel = true,
    predicted_viewmodel = true,
    gmod_hands = true,
}

local function displayHitboxes( ent, hitEnt, hitBox )
    local set = ent:GetHitboxSet()
    if not set then return end

    local count = ent:GetHitBoxCount( set )
    if not count or count == 0 then return end

    for hb = 0, count - 1 do
        local bone = ent:GetHitBoxBone( hb, set )
        local mins, maxs = ent:GetHitBoxBounds( hb, set )
        local matrix = bone and ent:GetBoneMatrix( bone )

        if matrix and mins then
            local col = ( ent == hitEnt and hb == hitBox ) and hitHitboxColor or hitboxColor
            debugoverlay.BoxAngles( matrix:GetTranslation(), mins, maxs, matrix:GetAngles(), DURATION, col )
        end
    end
end

hook.Add( "PostEntityFireBullets", "ShowBulletTracers", function( ent, data )
    if not ent:IsPlayer() then return end
    if not IsFirstTimePredicted() then return end

    local tr = data.Trace
    local col = bulletColor
    if tr.Entity == game.GetWorld() then
        col = missColor
    end

    debugoverlay.Line( tr.StartPos, tr.HitPos, DURATION, col, true )
    debugoverlay.Box( tr.HitPos, Vector( -1, -1, -1 ), Vector( 1, 1, 1 ), DURATION, col, true )

    for _, other in ipairs( ents.FindAlongRay( tr.StartPos, tr.HitPos, -SEARCH_PAD, SEARCH_PAD ) ) do
        if other ~= ent and IsValid( other ) and other:GetOwner() ~= ent and not ignoredClasses[other:GetClass()] and not other:IsWeapon() and other:GetModel() then
            displayHitboxes( other, tr.Entity, tr.HitBox )
        end
    end
end )
