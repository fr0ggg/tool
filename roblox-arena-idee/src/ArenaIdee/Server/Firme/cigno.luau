-- CIGNO (stella E, cavalcatura): il cigno ti difende come una chioccia arrabbiata. Appena qualcuno colpisce
-- lui o te (e comunque ogni tanto) allunga il collo e soffia "SSSH!": plana sopra il nemico mentre sotto
-- di lui si allarga un cerchio bianco, apre le ali enormi e le sbatte due volte. L'ondata di piume spinge
-- via e fa volare chi c'e' sotto; poi le piume ricadono piano tutto intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 255)

	local function hiss(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WHITE)
		local R = math.clamp(6 * math.sqrt(item.size or 1), 6, 10)
		S.hold(me, 1.8)
		local spot = S.ground(G.pos(t))
		local from = me.pos
		me.facing = G.flatDir(from, spot)
		S.pose(model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.25)
		S.say(model, "SSSH!", c, 0.9)
		S.warn(spot, R, 0.8, c)
		S.show("ring", spot, { c = c, r = R, n = 2, dur = 0.8 })
		-- plana sopra il cerchio
		S.anim(0.5, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(spot - me.facing * 1.5, S.ease.out(a)))
			end
		end)
		-- due colpi d'ala (il secondo e' quello che spinge)
		for n = 1, 2 do
			G.after(0.3 + (n - 1) * 0.5, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(70)), 0.15)
				S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(-70)), 0.15)
				G.after(0.2, function()
					if model.Parent then
						S.pose(model, "WingL", CFrame.Angles(0, 0, math.rad(-20)), 0.12)
						S.pose(model, "WingR", CFrame.Angles(0, 0, math.rad(20)), 0.12)
					end
				end, "ala giu")
			end, "ala su")
		end
		G.after(0.8, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.hit(me, spot, R, 9 * k, { knock = 55, up = 30, fx = item.fx, bag = rec })
			S.show("label", spot + UP * 5, { tx = "FLAP!", c = c, size = 0.9 })
			S.show("props", spot + UP * 3, { mode = "wedge", c = WHITE, c2 = Color3.fromRGB(230, 230, 220), n = 14, r = R, size = 0.5 })
			S.fx("pulse", { pos = spot, r = R, c = c })
			-- le piume ricadono piano
			for i = 1, 6 do
				local a = i * 1.05
				local p0 = spot + Vector3.new(math.cos(a) * R * 0.6, 7, math.sin(a) * R * 0.6)
				local f = S.part({ size = Vector3.new(0.5, 0.06, 1.1), color = WHITE, life = 2.2, cf = CFrame.new(p0) })
				S.anim(1.8, function(x)
					if f.Parent then
						f.CFrame = CFrame.new(p0 + Vector3.new(math.sin(x * 9 + i) * 0.8, -6.5 * x, 0)) * CFrame.Angles(math.sin(x * 7) * 0.6, x * 4, 0)
					end
				end)
			end
		end, "ondata di piume")
		G.after(1.2, function()
			if model.Parent then
				S.pose(model, "Head", CFrame.new(), 0.3)
				S.pose(model, "WingL", CFrame.new(), 0.3)
				S.pose(model, "WingR", CFrame.new(), 0.3)
			end
		end, "cigno calmo")
		return true
	end

	return {
		onUnit = function(u, rec)
			local owner = S.owner(rec)
			local hpMe, hpOwner = nil, nil
			local nextAuto, nextAny = G.now() + 0.3, 0
			u.special = { every = 0.25, range = 26, pause = 1.4, fn = function(me, target)
				local now = G.now()
				if now < nextAny then
					return false
				end
				-- qualcuno ci ha colpiti? (vita del cigno o del suo padrone calata)
				local hit = false
				local h1 = G.getHp(me)
				if hpMe and h1 < hpMe then
					hit = true
				end
				hpMe = h1
				if owner and owner.alive then
					local h2 = G.getHp(owner)
					if hpOwner and h2 < hpOwner then
						hit = true
					end
					hpOwner = h2
				end
				if not (hit or now >= nextAuto) then
					return false
				end
				if hiss(me, target, rec) then
					nextAny = now + 3.5
					nextAuto = now + 7
					return true
				end
				return false
			end }
		end,
	}
end
