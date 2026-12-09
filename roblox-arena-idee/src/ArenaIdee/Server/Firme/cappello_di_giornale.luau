-- CAPPELLO DI GIORNALE (stella N, buff): col cappellino di carta in testa i colpi ti scivolano via e
-- tornano indietro, come sempre. In piu' sopra il nemico un foglio di giornale gigante si piega da solo,
-- "CRIC... CROC...", nel vecchio gioco del SCHIOCCO DI CARTA: un triangolo con la tasca nascosta. Si alza
-- all'indietro (il cerchio e' l'avviso), "UNO... DUE...", e cala di scatto: "PAM!", la tasca si spalanca
-- con un colpo d'aria che lo sbalza via. Poi si ripiega e fa ancora un "pam!" piu' piccolo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(225, 222, 210)
	local INK = Color3.fromRGB(70, 70, 75)

	local function pop(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local cP = item.colors[1] or PAPER
		local cI = item.colors[2] or INK
		local L = 3.2
		-- il cappello di carta in testa (due triangoli e la fascia)
		local hat = {
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.5, 1.3), color = cP, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.25, 1.5, 1.3), color = cP, life = L }),
			S.part({ size = Vector3.new(2.7, 0.3, 0.35), color = cI, life = L }),
		}
		S.loop(function()
			if not (hat[1].Parent and u.alive and u.root) then
				return false
			end
			local hf = u.root.CFrame * CFrame.new(0, 3, 0)
			hat[1].CFrame = hf * CFrame.new(0.65, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			hat[2].CFrame = hf * CFrame.new(-0.65, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			hat[3].CFrame = hf * CFrame.new(0, -0.7, 0)
			return true
		end, L)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local air = G.fxColor(item.fx, Color3.fromRGB(245, 245, 240))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		-- il triangolo di carta: due meta' (wedge) con le righe stampate, e la tasca che si apre sotto
		local halves = {
			S.part({ shape = "Wedge", size = Vector3.new(0.2, 4, 3.5), color = cP, transp = 1, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.2, 4, 3.5), color = cP, transp = 1, life = L }),
		}
		local lines = {}
		for i = 1, 3 do
			lines[i] = S.part({ size = Vector3.new(0.22, 0.25, 3.6 - i * 0.9), color = cI, transp = 1, life = L })
		end
		local pocket = S.part({ shape = "Wedge", size = Vector3.new(0.2, 2.6, 2.4), color = Color3.fromRGB(205, 200, 185), transp = 1, life = L })
		-- pivot: l'angolo alto del triangolo, sopra il nemico ma un po' indietro verso di te
		local pivot = P - d * 3 + UP * 7
		local st = { ang = 0.4, open = 0 }
		S.loop(function()
			if not halves[1].Parent then
				return false
			end
			local base = CFrame.lookAt(pivot, pivot + d) * CFrame.Angles(-st.ang, 0, 0) * CFrame.new(0, -2, -2)
			halves[1].CFrame = base * CFrame.new(0, 0, -1.75)
			halves[2].CFrame = base * CFrame.new(0, 0, 1.75) * CFrame.Angles(0, math.pi, 0)
			for i = 1, 3 do
				lines[i].CFrame = base * CFrame.new(0.05, 1.5 - i * 0.9, 0)
			end
			pocket.CFrame = base * CFrame.new(0, -1.3 - st.open * 1.2, 0) * CFrame.Angles(st.open * 1.2, 0, 0)
			return true
		end, L)
		local function show()
			for _, p in ipairs({ halves[1], halves[2], lines[1], lines[2], lines[3], pocket }) do
				p.Transparency = 0
			end
		end
		S.say(P + UP * 10, "CRIC... CROC...", cI, 0.6)
		S.fx("poof", { c = cP, pos = pivot, r = 2 })
		show()
		S.warn(P, 4.2, 1.2, air)
		S.seq({
			{ 0.5, function()
				S.say(pivot + UP * 2, "UNO... DUE...", cI, 0.6)
				S.anim(0.6, function(a)
					st.ang = 0.4 + 1.2 * S.ease.out(a)
				end)
			end },
			{ 1.15, function()
				S.anim(0.1, function(a)
					st.ang = 1.6 - 2.6 * a
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				st.open = 1
				S.show("label", P + UP * 6, { tx = "PAM!", c = cI, size = 1.6 })
				S.show("ring", P + UP * 1, { c = air, r = 5 })
				S.show("props", P + UP * 2, { mode = "flat", c = cP, c2 = cI, n = 8, size = 0.5 })
				S.shake(P, 0.6)
				S.hit(u, P, 4.2, 9 * k, { knock = 18, up = 6, stun = 0.4, fx = item.fx, bag = bag })
				S.warn(P, 3.6, 0.8, air)
			end },
			{ 1.6, function()
				S.say(pivot, "ANCORA UNA PIEGA...", cI, 0.6)
				st.open = 0
				S.anim(0.4, function(a)
					st.ang = -1 + 1.9 * a
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.anim(0.08, function(a)
					st.ang = 0.9 - 1.9 * a
				end)
				st.open = 0.6
				S.show("label", P + UP * 5, { tx = "pam!", c = cI, size = 0.9 })
				S.hit(u, P, 3.6, 4 * k, { knock = 10, fx = item.fx, bag = bag })
				S.say(u.model, "CARTA CANTA!", cP, 0.7)
			end },
			{ 2.6, function()
				for _, p in ipairs({ halves[1], halves[2], lines[1], lines[2], lines[3], pocket }) do
					S.fade(p, 0.3)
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
			G.after(0.15, function()
				pop(ps, item)
			end, "cappello di giornale")
		end,
	}
end
