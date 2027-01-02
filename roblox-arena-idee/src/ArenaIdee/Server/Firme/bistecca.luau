-- BISTECCA (stella G, potenziamento): picchi piu' forte come sempre. In piu' accanto a te compare una
-- fiorentina gigante che sfrigola ("SFRIII!") e la impugni per l'osso come una racchetta. Per terra si
-- accende il ventaglio davanti: "SCIAFF!", manrovescio di carne che si allunga e sbatacchia; poi di
-- nuovo indietro, "SCIAFF!". Alla fine le dai un morso: "GNAM! PROTEINE!" e la bistecca sparisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MEAT = Color3.fromRGB(150, 60, 45)
	local FAT = Color3.fromRGB(245, 230, 205)
	local BONE = Color3.fromRGB(240, 235, 220)

	local function slap(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[1] or MEAT)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local st = { ang = math.rad(-75), len = 4 * sz, dir = S.dir(u, ps.aim) }
		local big = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = c, life = 3.2 })
		local small = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 2, 2), color = c, life = 3.2 })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.45, 3.4, 3.4), color = FAT, life = 3.2 })
		local bone = S.part({ size = Vector3.new(0.4, 0.7, 4), color = BONE, life = 3.2 })
		local cross = S.part({ size = Vector3.new(2.6, 0.7, 0.4), color = BONE, life = 3.2 })
		local all = { big, small, rim, bone, cross }
		S.loop(function(dt, t)
			if not (u.alive and u.root and big.Parent) then
				return false
			end
			local f = CFrame.Angles(0, st.ang, 0):VectorToWorldSpace(st.dir)
			local piv = G.pos(u) + UP * 0.8 + f * 1.2
			local wob = math.sin(t * 14) * 0.15
			local L = st.len
			local cf = S.face(piv, f)
			local flat = CFrame.Angles(wob, 0, math.pi / 2)
			bone.Size = Vector3.new(0.4, 0.7, L + 1.5)
			bone.CFrame = cf * CFrame.new(0, 0, -(L + 1.5) / 2)
			cross.CFrame = cf * CFrame.new(0, 0, -L * 0.62)
			big.Size = Vector3.new(0.6, L * 0.75, L * 0.75)
			rim.Size = Vector3.new(0.45, L * 0.82, L * 0.82)
			big.CFrame = cf * CFrame.new(-L * 0.3, 0, -L * 0.62) * flat
			rim.CFrame = cf * CFrame.new(-L * 0.3, -0.05, -L * 0.62) * flat
			small.Size = Vector3.new(0.6, L * 0.5, L * 0.5)
			small.CFrame = cf * CFrame.new(L * 0.25, 0, -L * 0.62) * flat
			return true
		end, 3.2)
		S.say(u.model, "SFRIII!", c, 0.8)
		S.show("smoke", big, { c = Color3.fromRGB(230, 230, 230), n = 5, r = 2 })
		local function swing(from, to, tag, dmg)
			if not (u.alive and big.Parent) then
				return
			end
			S.anim(0.12, function(a)
				st.len = (4 + 8 * a) * sz
			end)
			S.anim(0.22, function(a)
				st.ang = from + (to - from) * S.ease.out(a)
			end, function()
				S.anim(0.25, function(a)
					st.len = (12 - 8 * a) * sz
				end)
			end)
			S.show("label", G.pos(u) + st.dir * 8 + UP * 5, { tx = tag, c = c, size = 1.2 })
			S.fx("swing", { arc = 140, c = c, model = u.model, n = 1, reach = 14 })
			S.cone(u, G.pos(u), st.dir, 17, 120, dmg * k, { knock = 45, fx = item.fx, bag = bag })
		end
		S.seq({
			{ 0.2, function()
				local e = S.enemy(u, 40)
				if e then
					st.dir = G.flatDir(G.pos(u), G.pos(e))
				end
				S.warn(S.ground(G.pos(u) + st.dir * 9), 8, 0.75, c)
			end },
			{ 0.95, function()
				swing(math.rad(-75), math.rad(75), "SCIAFF!", 9)
			end },
			{ 1.3, function()
				if u.alive then
					S.warn(S.ground(G.pos(u) + st.dir * 9), 8, 0.6, c)
				end
			end },
			{ 1.9, function()
				swing(math.rad(75), math.rad(-75), "SCIAFF!", 7)
			end },
			{ 2.5, function()
				if not (u.alive and big.Parent) then
					return
				end
				S.say(u.model, "GNAM! PROTEINE!", FAT, 1)
				S.fx("buff", { c = c, model = u.model, stat = "power", time = 1 })
				for i = 1, #all do
					S.fade(all[i], 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			slap(ps, item)
		end,
	}
end
