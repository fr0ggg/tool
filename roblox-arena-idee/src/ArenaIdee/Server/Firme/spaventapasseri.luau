-- SPAVENTAPASSERI (stella D): resta piantato come esca, come sempre, ma ogni tanto agita le braccia
-- di paglia ("VIA DALL'ORTO!"): tre corvi arrivano dall'alto, girano in tondo sopra il nemico (cerchio
-- d'avviso) e scendono in picchiata uno dopo l'altro a beccarlo ("BECK!"). Poi la faccia di sacco
-- si storce in una smorfia ("BUUUH!"): anello d'avviso, e chi e' vicino scappa via spaventato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STRAW = Color3.fromRGB(230, 195, 90)
	local CROW = Color3.fromRGB(35, 35, 45)
	local SACK = Color3.fromRGB(190, 160, 110)

	local function flap(me, rec)
		local item = rec.item
		local model = me.model
		if not (model and model.Parent and S.alive(rec)) then
			return false
		end
		local k = S.mul(item)
		local t = S.enemy(me, 30)
		if not t then
			return false
		end
		S.hold(me, 3)
		local spot = S.ground(G.pos(t))
		S.say(model, "VIA DALL'ORTO!", STRAW, 1)
		S.show("props", model, { mode = "wedge", c = STRAW, n = 6, r = 3, size = 0.3 })
		-- braccia di paglia che si agitano
		for i = 0, 3 do
			G.after(i * 0.2, function()
				if model.Parent then
					local up = (i % 2 == 0) and -150 or -100
					S.pose(model, "ArmL", CFrame.Angles(0, 0, math.rad(up)), 0.18)
					S.pose(model, "ArmR", CFrame.Angles(0, 0, math.rad(-up)), 0.18)
				end
			end, "firma")
		end
		S.warn(spot, 4, 0.9, CROW)
		-- tre corvi girano sopra il bersaglio e poi scendono in picchiata
		local crows = {}
		local done = {}
		for i = 1, 3 do
			local c = S.prop("bird", "crow", { CROW, Color3.fromRGB(240, 190, 40) }, 1.4)
			S.remove(c, 2.4)
			crows[i] = c
		end
		S.anim(0.9 + 3 * 0.25, function(a, dt)
			local tt = a * 1.65
			for i = 1, 3 do
				local c = crows[i]
				if c.Parent then
					local dive = math.clamp((tt - 0.9 - (i - 1) * 0.25) / 0.2, 0, 1)
					local ang = tt * 5 + i * 2.1
					local p = spot + Vector3.new(math.cos(ang) * 5, 10 - tt * 2, math.sin(ang) * 5)
					p = p:Lerp(spot + UP * 1.5, dive)
					S.place(c, CFrame.lookAt(p, p + Vector3.new(-math.sin(ang), -dive, math.cos(ang))))
					if dive >= 1 and not done[i] then
						done[i] = true
						S.hit(me, spot, 3.5, 4 * k, { knock = 8, fx = item.fx, bag = rec })
						S.show("label", spot + UP * 3, { tx = "BECK!", c = CROW })
						S.show("props", spot + UP, { mode = "wedge", c = CROW, n = 4, r = 2, size = 0.25 })
						S.fade(c, 0.3)
					end
				end
			end
		end)
		-- la smorfia della faccia di sacco
		S.seq({
			{ 1.8, function()
				if model.Parent and S.alive(rec) then
					S.say(model, "GRRR...", SACK, 0.7)
					S.warn(S.ground(me.pos), 9, 0.7, SACK)
					S.pose(model, "Head", CFrame.Angles(math.rad(-15), 0, math.rad(12)), 0.3)
				end
			end },
			{ 2.5, function()
				if not (model.Parent and S.alive(rec) and me.alive) then
					return
				end
				S.say(model, "BUUUH!", Color3.fromRGB(255, 120, 60), 0.9)
				S.show("ring", model, { c = SACK, n = 3, r = 9 })
				S.show("glyphs", model, { tx = "!?", c = Color3.fromRGB(255, 255, 255), n = 6, mode = "burst" })
				S.hit(me, S.ground(me.pos), 9, 3 * k, { knock = 60, up = 20, bag = rec })
				local list = S.targets(me.team, me.pos, 9)
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, me)
				end
				S.pose(model, "Head", CFrame.new(), 0.3)
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 6, range = 30, pause = 2.8, fn = function(me)
				return flap(me, rec)
			end }
		end,
	}
end
