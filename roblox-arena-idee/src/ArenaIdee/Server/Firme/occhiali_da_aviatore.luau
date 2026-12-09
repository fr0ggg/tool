-- OCCHIALI DA AVIATORE (stella Q, move): occhialoni giu' e plani nel vento, come sempre. In piu' gli
-- occhialoni giganti si staccano e volano da soli sbattendo la cinghia di cuoio come due ali, "VROOOM!":
-- arrivati al nemico gli disegnano attorno un GIRO DELLA MORTE di fumo bianco, sbuffo dopo sbuffo (il cerchio
-- e' l'avviso). Quando il cerchio di fumo si chiude, "LOOP!", si stringe come un lazo e lo fa girare in aria
-- come una trottola: "GIRAVOLTA!". Gli occhialoni fanno un luccichio di saluto e tornano da te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEATHER = Color3.fromRGB(140, 90, 50)
	local GOLD = Color3.fromRGB(230, 185, 70)
	local GLASS = Color3.fromRGB(170, 220, 255)
	local SMOKE = Color3.fromRGB(245, 245, 245)
	local PUFFS = 12

	local function loop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or LEATHER
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, SMOKE)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.4
		local R = 4.6
		local C = P + UP * (R + 0.6)
		local rims, lenses = {}, {}
		for i = 1, 2 do
			rims[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2, 2), color = cG, mat = "Metal", life = L })
			lenses[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 1.6, 1.6), color = GLASS, mat = "Glass", transp = 0.2, life = L })
		end
		local wingL = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		local wingR = S.part({ size = Vector3.new(2.6, 0.15, 0.7), color = cL, mat = "Fabric", life = L })
		-- pos e fwd: dove sono gli occhialoni e dove guardano
		local st = { pos = G.pos(u) + UP * 4, fwd = d }
		S.loop(function(dt, t)
			if not wingL.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + st.fwd)
			local flap = math.sin(t * 18) * 0.7
			for i = 1, 2 do
				local x = (i == 1) and -0.75 or 0.75
				rims[i].CFrame = cf * CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
				lenses[i].CFrame = cf * CFrame.new(x, 0, -0.05) * CFrame.Angles(0, math.pi / 2, 0)
			end
			wingL.CFrame = cf * CFrame.new(-1.7, 0, 0.2) * CFrame.Angles(0, 0, flap) * CFrame.new(-1.2, 0, 0)
			wingR.CFrame = cf * CFrame.new(1.7, 0, 0.2) * CFrame.Angles(0, 0, -flap) * CFrame.new(1.2, 0, 0)
			return u.alive
		end, L)
		S.say(st.pos + UP * 2, "VROOOM!", cG, 0.6)
		-- punto del giro: th = 0 in basso, poi avanti, in alto e indietro
		local function at(th)
			return C + d * math.sin(th) * R - UP * math.cos(th) * R
		end
		local start = st.pos
		S.anim(0.55, function(a)
			st.pos = start:Lerp(at(0), S.ease.inOut(a))
		end)
		local puffs = {}
		S.seq({
			{ 0.55, function()
				S.warn(P, 4, 1.35, c)
				local made = 0
				S.anim(1.1, function(a)
					local th = a * 2 * math.pi
					st.pos = at(th)
					st.fwd = (at(th + 0.1) - at(th)).Unit
					local want = math.floor(a * PUFFS)
					while made < want do
						made = made + 1
						puffs[made] = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = SMOKE, transp = 0.2, cf = CFrame.new(at(made * 2 * math.pi / PUFFS)), life = 2.2 })
					end
				end)
			end },
			{ 1.65, function()
				S.show("label", C + UP * (R + 2), { tx = "LOOP!", c = cG, size = 1.1 })
				st.fwd = -d
				local p0 = st.pos
				S.anim(0.4, function(a)
					st.pos = p0 + UP * 4 * a - d * 3 * a
					for i = 1, #puffs do
						local q = puffs[i]
						if q.Parent then
							local home = at(i * 2 * math.pi / PUFFS)
							q.CFrame = CFrame.new(home:Lerp(C - UP * R * 0.5, a * a))
						end
					end
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "GIRAVOLTA!", c = cL, size = 1.2 })
				S.show("ring", P + UP * 1, { c = SMOKE, r = 4 })
				S.hit(u, P, 4, 9 * k, { knock = 6, up = 26, stun = 0.7, fx = item.fx, bag = bag })
				S.status(e, "confuse", 1.2)
				for i = 1, #puffs do
					S.fade(puffs[i], 0.4)
				end
			end },
			{ 2.3, function()
				S.show("sparkle", st.pos, { c = cG, n = 6 })
				local p0 = st.pos
				S.anim(0.7, function(a)
					local home = u.alive and (G.pos(u) + UP * 3) or p0
					st.pos = p0:Lerp(home, S.ease.inOut(a))
					local dv = home - p0
					if dv.Magnitude > 0.1 then
						st.fwd = Vector3.new(dv.X, 0, dv.Z).Magnitude > 0.1 and Vector3.new(dv.X, 0, dv.Z).Unit or st.fwd
					end
				end, function()
					for i = 1, 2 do
						S.fade(rims[i], 0.3)
						S.fade(lenses[i], 0.3)
					end
					S.fade(wingL, 0.3)
					S.fade(wingR, 0.3)
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				loop(ps, item)
			end, "occhiali_da_aviatore")
		end,
	}
end
