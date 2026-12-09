-- AUDIOGUIDA (stella R, buff): una voce calma ti spiega tutto e diventi piu' forte, come sempre. In piu' ti
-- spunta in mano il telecomandone nero dell'audioguida: "BIP... BIP... 7!". Sotto il nemico sale un
-- piedistallo con la targhetta del numero e dall'alto si accende il faretto da museo (il cerchio e' l'avviso):
-- "OPERA NUMERO 7: NOTATE LA POSA...", e lui resta immobile come una scultura. Poi la voce, calmissima:
-- "E ORA... LA SALA SUCCESSIVA!": la grande FRECCIA arancione del percorso arriva di lato e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 38)
	local ORANGE = Color3.fromRGB(255, 140, 40)
	local MARBLE = Color3.fromRGB(235, 232, 225)
	local WARM = Color3.fromRGB(255, 235, 170)

	local function exhibit(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BLACK
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local num = tostring(math.random(2, 9))
		local L = 3.3
		local set = S.part({ size = Vector3.new(0.7, 2.4, 0.45), color = cB, life = L })
		local pad = S.part({ size = Vector3.new(0.5, 0.9, 0.08), color = cO, neon = true, life = L })
		S.loop(function()
			if not (set.Parent and u.root) then
				return false
			end
			local cf = u.root.CFrame * CFrame.new(1.3, 0.8, -1.2) * CFrame.Angles(0.5, 0, 0)
			set.CFrame = cf
			pad.CFrame = cf * CFrame.new(0, -0.2, -0.25)
			return u.alive
		end, L)
		S.say(set, "BIP... BIP... " .. num .. "!", cO, 0.8)
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local plinth = S.part({ shape = "Cylinder", size = Vector3.new(1, 5, 5), color = MARBLE, mat = "Marble", life = L })
		local tag = S.part({ size = Vector3.new(1.4, 0.9, 0.12), color = WARM, life = L })
		local shaft = S.part({ size = Vector3.new(0.6, 1.4, 4), color = cO, life = L })
		local tip = S.part({ size = Vector3.new(0.6, 2, 2), color = cO, life = L })
		-- py: salita del piedistallo; ax: distanza della freccia dal nemico (di lato)
		local st = { py = -1.2, ax = 14 }
		local A = P + side * 1
		S.loop(function()
			if not plinth.Parent then
				return false
			end
			plinth.CFrame = CFrame.new(P + UP * st.py) * CFrame.Angles(0, 0, math.pi / 2)
			tag.CFrame = CFrame.lookAt(P - d * 2.6 + UP * (st.py + 0.2), P - d * 4 + UP * (st.py + 0.2))
			local ac = CFrame.lookAt(A + side * st.ax + UP * 2, A + UP * 2)
			shaft.CFrame = ac * CFrame.new(0, 0, 0)
			tip.CFrame = ac * CFrame.new(0, 0, -2.2) * CFrame.Angles(math.pi / 4, 0, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.py = -1.2 + 1.5 * S.ease.back(a)
		end)
		S.say(tag, num, BLACK, 2)
		S.show("spot", P, { c = WARM, dur = 1.6 })
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.4, function()
				S.show("bubble", set, { tx = "OPERA NUMERO " .. num .. ": NOTATE LA POSA...", c = WARM, dur = 1.2 })
			end },
			{ 0.78, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "IN POSA!", c = WARM, size = 1 })
				S.show("sparkle", P + UP * 3, { c = WARM, n = 8 })
				S.hit(u, P, 3, 4 * k, { knock = 0, stun = 1.1, fx = item.fx, bag = bag })
			end },
			{ 1.3, function()
				S.show("bubble", set, { tx = "E ORA... LA SALA SUCCESSIVA!", c = cO, dur = 0.9 })
				S.warn(P, 3.4, 0.7, c)
				st.ax = 10
			end },
			{ 1.75, function()
				S.anim(0.22, function(a)
					st.ax = 10 - 11 * S.ease.inOut(a)
				end)
			end },
			{ 2.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "AVANTI!", c = cO, size = 1.3 })
				S.show("smoke", P + side * 2 + UP * 2, { c = WARM, n = 4 })
				S.hit(u, P + side * 3, 4.2, 9 * k, { knock = 32, up = 6, fx = item.fx, bag = bag })
			end },
			{ 2.5, function()
				S.anim(0.4, function(a)
					st.py = 0.3 - 1.5 * a
				end)
				for _, p in ipairs({ shaft, tip, tag, set, pad }) do
					S.fade(p, 0.4)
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
				exhibit(ps, item)
			end, "audioguida")
		end,
	}
end
