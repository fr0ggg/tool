-- FIORE DI ZUCCA (stella S, throw): il fiore spiaccicato resta (ma senza scottare). In piu' accanto al nemico
-- spunta un FIORE DI ZUCCA enorme, arancione e a forma di trombetta, che si gira verso di lui: "BUONGIORNO!".
-- Come una tromba d'orchestra suona la sveglia: "TU!" e "TU!", due squilli che lo spingono e lo fanno
-- ballare (il cerchio e' l'avviso), con i petali che si gonfiano a ogni nota. Poi prende fiato e
-- "TU-TU-TUUU!": l'ultimo squillo lo spara via. Ed e' gia' mezzogiorno: il fiore si richiude e si fa un pisolino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local YELLOW = Color3.fromRGB(255, 215, 60)
	local STEM = Color3.fromRGB(80, 150, 60)
	local NP = 5

	-- niente fiore bollente: si tolgono solo le bruciature
	local function cool(fx)
		local o = {}
		for name, v in pairs(fx or {}) do
			if name ~= "fire" then
				o[name] = v
			end
		end
		return o
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local fx = cool(item.fx)
				local cO = item.colors[1] or ORANGE
				local cY = item.colors[2] or YELLOW
				local c = G.fxColor(fx, cY)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local F = S.ground(P + side * 8)
				local aim = G.flatDir(F, P)
				local L = 3.6
				local stem = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.6, 0.6), color = STEM, life = L })
				local cup = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 2.4), color = STEM, life = L })
				local core = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 2), color = cY, neon = true, life = L })
				local petals = {}
				for i = 1, NP do
					petals[i] = S.part({ shape = "Ball", size = Vector3.new(1.8, 0.3, 4.2), color = cO, life = L })
				end
				-- y = quanto e' spuntato, open = apertura dei petali, puff = gonfiore della nota
				local st = { y = 0, open = 0.2, puff = 0 }
				local mouth = F + UP * 4 + aim * 4
				S.loop(function(dt, t)
					if not stem.Parent then
						return false
					end
					local base = F - UP * 6 * (1 - st.y)
					stem.CFrame = CFrame.new(base + UP * 2) * CFrame.Angles(0, 0, math.pi / 2)
					local head = CFrame.lookAt(base + UP * 4, base + UP * 4 + aim)
					cup.CFrame = head
					core.CFrame = head * CFrame.new(0, 0, -1.2)
					local sp = st.open + st.puff * 0.35
					for i = 1, NP do
						local a = i * math.pi * 2 / NP + t * 0.5
						petals[i].CFrame = head * CFrame.Angles(0, 0, a) * CFrame.new(0, 0.6, -1.2) * CFrame.Angles(sp, 0, 0) * CFrame.new(0, 0, -2)
					end
					mouth = (head * CFrame.new(0, 0, -4)).Position
					return S.alive(rec) and u.alive
				end, L)
				S.anim(0.4, function(a)
					st.y = S.ease.back(a)
					st.open = 0.2 + 0.5 * a
				end, function()
					S.say(cup, "BUONGIORNO!", cO, 0.8)
				end)
				S.warn(P, 4, 1.2, c)
				local function toot(at, dmg, big)
					S.seq({
						{ at - 0.25, function()
							S.anim(0.25, function(a)
								st.puff = a
							end)
						end },
						{ at, function()
							st.puff = 0
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", mouth + UP * 2, { tx = big and "TU-TU-TUUU!" or "TU!", c = cY, size = big and 1.2 or 0.8 })
							S.show("ring", mouth, { c = cO, r = big and 7 or 4 })
							S.fx("cone", { c = cY, dir = aim, from = mouth, range = 12 })
							S.cone(u, mouth, aim, 12, 50, dmg, { knock = big and 32 or 10, up = big and 12 or 6, fx = fx, bag = rec })
						end },
					})
				end
				toot(0.8, 3 * k, false)
				toot(1.3, 3 * k, false)
				S.seq({
					{ 1.5, function()
						S.say(cup, "FIIUH...", cY, 0.5)
						S.warn(P, 4.5, 0.75, c)
					end },
				})
				toot(2.25, 8 * k, true)
				S.seq({
					{ 2.7, function()
						S.say(cup, "MEZZOGIORNO... PISOLINO", cO, 0.8)
						S.anim(0.4, function(a)
							st.open = 0.7 - 0.85 * a
						end)
					end },
					{ 3.2, function()
						S.fade(stem, 0.3)
						S.fade(cup, 0.3)
						S.fade(core, 0.3)
						for i = 1, NP do
							S.fade(petals[i], 0.3)
						end
					end },
				})
			end, "fiore di zucca")
		end,
	}
end
