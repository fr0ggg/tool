-- TURBOLENZA (stella K, aura): allacciate le cinture! Tutti attorno a te ballano e sbattono, come sempre. In
-- piu' sopra il nemico si accende il cartellino luminoso con la cintura, "DING!", e da terra due CINTURE di
-- sicurezza giganti gli si chiudono addosso: "CLIC!". Poi arriva il vuoto d'aria: il pavimento sotto di lui
-- sobbalza, "BUMP! BUMP!" (il cerchio avvisa ogni volta), e all'ultimo scossone la fibbia salta: "SBALZONE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SIGN = Color3.fromRGB(45, 50, 60)
	local LAMP = Color3.fromRGB(255, 210, 70)
	local BELT = Color3.fromRGB(70, 90, 140)
	local METAL = Color3.fromRGB(205, 210, 220)

	local function seatbelt(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or Color3.fromRGB(150, 155, 165)
		local c = G.fxColor(item.fx, LAMP)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local sd = Vector3.new(-d.Z, 0, d.X)
			local L = 3.4
			local sign = S.part({ size = Vector3.new(3.4, 1.8, 0.4), color = SIGN, life = L })
			local lamp = S.part({ size = Vector3.new(2.6, 1.1, 0.1), color = LAMP, neon = true, life = L })
			local icon = S.part({ size = Vector3.new(1.8, 0.25, 0.12), color = SIGN, life = L })
			local floor = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 8, 8), color = cG, mat = "Fabric", life = L })
			local straps = {}
			for i = 1, 2 do
				straps[i] = S.part({ size = Vector3.new(0.8, 0.15, 1), color = BELT, mat = "Fabric", life = L })
			end
			local buckle = S.part({ size = Vector3.new(1, 0.7, 0.3), color = METAL, mat = "Metal", transp = 1, life = L })
			-- close = cinture chiuse (0..1), bump = sobbalzo del pavimento, burst = fibbia saltata
			local st = { close = 0, bump = 0, burst = 0, blink = true, g = 0.1 }
			S.loop(function(dt, t)
				if not sign.Parent then
					return false
				end
				local shake = st.bump * 0.4
				local scf = CFrame.lookAt(P + UP * (8 + shake), P + UP * (8 + shake) - d) * CFrame.Angles(0, 0, math.sin(t * 20) * shake * 0.3)
				sign.Size = Vector3.new(3.4, 1.8, 0.4) * st.g
				sign.CFrame = scf
				lamp.CFrame = scf * CFrame.new(0, 0, -0.22)
				if not st.off then
					lamp.Transparency = (st.blink and math.floor(t * 4) % 2 == 0) and 0.7 or 0
				end
				icon.CFrame = scf * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, 0.3)
				local fy = 0.2 + st.bump * 1.6
				floor.CFrame = CFrame.new(P + UP * fy) * CFrame.Angles(0, 0, math.pi / 2)
				local K = P + UP * (2.4 + st.bump * 1.6) - d * 0.9
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					local A = P + sd * (3.2 * s) + UP * (fy + 0.2)
					local B = A:Lerp(K + sd * (0.3 * s), st.close) + sd * (st.burst * 4 * s) + UP * (st.burst * 2)
					local len = math.max(0.2, (B - A).Magnitude)
					straps[i].Size = Vector3.new(0.8, 0.15, len)
					straps[i].CFrame = CFrame.lookAt((A + B) / 2, B)
				end
				buckle.CFrame = CFrame.lookAt(K, K - d) + UP * (st.burst * 5)
				return t < L - 0.05
			end, L)
			S.anim(0.3, function(a)
				st.g = 0.1 + 0.9 * S.ease.back(a)
			end)
			S.say(P + UP * 10.5, "DING!", LAMP, 0.6)
			S.warn(P, 4, 1, c)
			local function bump(dmg, up)
				S.anim(0.3, function(a)
					st.bump = math.sin(a * math.pi)
				end)
				if u.alive then
					S.show("label", P + UP * 6, { tx = "BUMP!", c = LAMP, size = 1 })
					S.shake(P, 0.6)
					S.hit(u, P, 4.2, dmg, { knock = 0, up = up, fx = item.fx, bag = bag })
				end
			end
			S.seq({
				{ 0.3, function()
					S.anim(0.4, function(a)
						st.close = S.ease.out(a)
					end)
				end },
				{ 0.75, function()
					buckle.Transparency = 0
					st.blink = false
					if u.alive then
						S.say(buckle, "CLIC!", METAL, 0.4)
						S.hit(u, P, 4, 2 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = bag })
					end
				end },
				{ 1.0, function()
					st.blink = true
					S.say(sign, "VUOTO D'ARIA!", LAMP, 0.6)
					S.warn(P, 4.2, 0.6, c)
				end },
				{ 1.6, function()
					bump(2 * k, 10)
					S.warn(P, 4.2, 0.55, c)
				end },
				{ 2.15, function()
					bump(2 * k, 12)
					S.warn(P, 5.5, 0.6, LAMP)
					S.say(sign, "SI PREGA DI RESTARE SEDUTI!", LAMP, 0.7)
				end },
				{ 2.75, function()
					S.anim(0.3, function(a)
						st.burst = S.ease.out(a)
						st.bump = math.sin(a * math.pi)
					end)
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SBALZONE!", c = LAMP, size = 1.3 })
					S.fx("pop", { c = METAL, pos = P + UP * 2, r = 4 })
					S.hit(u, P, 5.5, 5 * k, { knock = 26, up = 18, fx = item.fx, bag = bag })
				end },
				{ 3.1, function()
					st.off = true
					S.fade(sign, 0.25)
					S.fade(lamp, 0.25)
					S.fade(icon, 0.25)
					S.fade(floor, 0.25)
					S.fade(buckle, 0.25)
					for i = 1, 2 do
						S.fade(straps[i], 0.25)
					end
				end },
			})
		end, "turbolenza")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			seatbelt(ps, item)
		end,
	}
end
