-- GORGONZOLA (stella J, aura): la nuvola di puzza che tiene tutti lontani resta. In piu' sopra la tua
-- testa compare una fetta di gorgonzola e ne escono due SCIE DI PROFUMO verdi, ondeggianti come nei
-- cartoni: strisciano fino al naso del nemico (cerchio verde sotto di lui) e lo agganciano. "SNIFF...?":
-- lo sollevano e lo tirano verso il formaggio, lui galleggia rapito... finche' non si accorge di cosa
-- sta annusando: "BLEAH!", e la puzza lo spara via lontano, tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CHEESE = Color3.fromRGB(245, 235, 200)
	local VEIN = Color3.fromRGB(80, 160, 150)
	local STINK = Color3.fromRGB(150, 210, 80)
	local N = 6

	local function profumo(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cC = item.colors[1] or CHEESE
		local cV = item.colors[2] or VEIN
		local cS = G.fxColor(item.fx, STINK)
		local L = 3.2
		local wedge = S.part({ shape = "Wedge", size = Vector3.new(1.6, 2, 3), color = cC, life = L })
		local veins = S.part({ size = Vector3.new(1.65, 0.3, 2), color = cV, life = L })
		local trails = {}
		for j = 1, 2 do
			trails[j] = {}
			for i = 1, N do
				trails[j][i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (1.3 - i * 0.1), color = cS, transp = 1, life = L })
			end
		end
		local st = { reach = 0, hooked = false, gone = false }
		local P = S.ground(G.pos(e))
		S.loop(function(dt, t)
			if not (wedge.Parent and u.alive) then
				return false
			end
			local C = G.pos(u) + UP * 5.5
			wedge.CFrame = CFrame.new(C) * CFrame.Angles(0, t * 1.5, 0)
			veins.CFrame = wedge.CFrame * CFrame.new(0, -0.4, 0.3) * CFrame.Angles(0.6, 0, 0)
			local T = (st.hooked and e.alive) and (G.pos(e) + UP * 1.5) or (P + UP * 3.5)
			local side = G.flatDir(C, T)
			side = Vector3.new(-side.Z, 0, side.X)
			for j = 1, 2 do
				local sg = (j == 1) and 1 or -1
				for i = 1, N do
					local b = trails[j][i]
					local f = i / N
					if st.gone or f > st.reach then
						b.Transparency = 1
					else
						b.Transparency = 0.35
						local wob = math.sin(t * 7 + i * 1.3 + j * 2) * 1.4 * math.sin(f * math.pi)
						b.CFrame = CFrame.new(C:Lerp(T, f) + side * (wob * sg + sg * 0.5 * (1 - f)) + UP * math.sin(f * math.pi) * 2)
					end
				end
			end
			return true
		end, L)
		S.say(wedge, "PROFUMINO!", cC, 0.7)
		S.anim(0.7, function(a)
			st.reach = a
		end)
		S.warn(P, 3.5, 0.8, cS)
		S.seq({
			{ 0.8, function()
				if not (u.alive and e.alive) then
					return
				end
				st.hooked = true
				S.say(e.model, "SNIFF...?", cS, 0.8)
				S.show("label", G.pos(e) + UP * 6, { tx = "SNIFF!", c = cS, size = 0.9 })
				-- lo tira verso di te: il colpo parte da dietro di lui
				local d = G.flatDir(G.pos(u), G.pos(e))
				S.hit(u, S.ground(G.pos(e)) + d * 3, 4, 4 * k, { knock = 20, up = 14, fx = item.fx, bag = bag })
				S.status(e, "lift", 1, 1, u)
			end },
			{ 1.5, function()
				if not (u.alive and e.alive) then
					return
				end
				S.say(e.model, "...MA E' FORMAGGIO!", cV, 0.6)
				st.W = S.ground(G.pos(e))
				S.warn(st.W, 4.5, 0.65, cS)
			end },
			{ 2.15, function()
				if not u.alive then
					return
				end
				st.gone = true
				local T = st.W or P
				S.show("label", T + UP * 6, { tx = "BLEAH!", c = cS, size = 1.4 })
				S.show("smoke", T + UP * 2, { c = cS, n = 10 })
				local _, list = S.hit(u, T, 4.5, 9 * k, { knock = 42, up = 10, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5, 1, u)
				end
				S.fade(wedge, 0.5)
				S.fade(veins, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			profumo(ps, item)
		end,
	}
end
