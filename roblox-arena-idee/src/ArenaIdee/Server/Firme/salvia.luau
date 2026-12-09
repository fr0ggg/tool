-- SALVIA (stella S, buff): come sempre la salvia ti salva da veleni, fuoco e brutti stati. In piu' attorno
-- al nemico spuntano tre FOGLIE di salvia gigantesche, grigioverdi e morbide come il velluto, che ondeggiano:
-- "MORBIDISSIME...". Si chiudono su di lui in una coccola vellutata (il cerchio e' l'avviso), "COCCOLA!",
-- e lo cullano finche' si addormenta: "ZZZ". Poi "SVEGLIA!": le foglie si spalancano di scatto tutte
-- insieme come un fiore che scatta, e lo fanno saltare via ancora mezzo assonnato.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAGE = Color3.fromRGB(150, 170, 145)
	local VEIN = Color3.fromRGB(205, 215, 195)
	local SUN = Color3.fromRGB(255, 200, 120)
	local NL = 3

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SAGE
		local cV = item.colors[2] or VEIN
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		print("DBG start", G.now(), P, G.pos(u))
		local L = 3.5
		local leaves, veins, frames = {}, {}, {}
		for i = 1, NL do
			local a = (i - 1) * math.pi * 2 / NL
			local out = Vector3.new(math.cos(a), 0, math.sin(a))
			local base = P + out * 2.3
			frames[i] = CFrame.lookAt(base, base + out)
			leaves[i] = S.part({ shape = "Ball", size = Vector3.new(3.4, 7, 0.45), color = cS, mat = "Fabric", life = L })
			veins[i] = S.part({ size = Vector3.new(0.18, 6, 0.5), color = cV, mat = "Fabric", life = L })
		end
		-- lean: >0 aperte verso fuori, <0 chiuse sopra di lui; grow: quanto sono spuntate
		local st = { lean = 0.9, grow = 0, rock = 0 }
		S.loop(function(dt, t)
			if not leaves[1].Parent then
				return false
			end
			for i = 1, NL do
				local wob = math.sin(t * 3 + i) * 0.08 + math.sin(t * 4) * 0.18 * st.rock
				local cf = frames[i] * CFrame.new(0, -7 * (1 - st.grow), 0) * CFrame.Angles(-(st.lean + wob), 0, 0)
				leaves[i].CFrame = cf * CFrame.new(0, 3.5, 0)
				veins[i].CFrame = cf * CFrame.new(0, 3.3, -0.05)
			end
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.grow = S.ease.back(a)
		end, function()
			S.say(P + UP * 8, "MORBIDISSIME...", cS, 0.8)
			S.show("sparkle", P + UP * 3, { c = cV, n = 8 })
		end)
		S.warn(P, 3.5, 1.0, c)
		S.seq({
			{ 0.7, function()
				S.anim(0.3, function(a)
					st.lean = 0.9 - 1.25 * S.ease.inOut(a)
				end)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "COCCOLA!", c = cV, size = 1 })
				local _, list = S.hit(u, P, 3.5, 3 * k, { knock = 1, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "sleep", 1.2)
				end
				st.rock = 1
				S.show("glyphs", P + UP * 6, { tx = "ZZZ", c = cV, n = 5, mode = "rise" })
			end },
			{ 1.75, function()
				st.rock = 0
				S.warn(P, 4.5, 0.65, SUN)
				S.say(P + UP * 8, "SVEGLIA!", SUN, 0.7)
				S.anim(0.55, function(a)
					st.lean = -0.35 + 0.2 * math.sin(a * math.pi * 6) * a
				end)
			end },
			{ 2.4, function()
				S.anim(0.15, function(a)
					st.lean = -0.35 + 1.95 * a
				end)
				if not u.alive then
					return
				end
				S.show("ring", P + UP, { c = cS, r = 6 })
				local ee = S.enemy(u, 60)
				print("DBG salvia", G.now(), P, ee and G.pos(ee), u.alive)
				S.hit(u, P, 4.5, 8 * k, { knock = 22, up = 16, fx = item.fx, bag = bag })
			end },
			{ 3.05, function()
				for i = 1, NL do
					S.fade(leaves[i], 0.35)
					S.fade(veins[i], 0.35)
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
			G.after(0.2, function()
				go(ps, item)
			end, "salvia")
		end,
	}
end
