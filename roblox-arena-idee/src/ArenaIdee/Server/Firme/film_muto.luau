-- FILM MUTO (stella M, aura): tutto diventa in bianco e nero e i nemici vanno a scatti, come sempre. In
-- piu' attorno al nemico parte una vecchia comica: suona il pianino ("PLIN PLON~"), dall'alto cala un
-- CARTELLO con la cornice: "INTANTO, IN ARENA...". Ai suoi piedi c'e' un'asse di legno: il cartello
-- "OCCHIO ALL'ASSE!" e... "TOC!", l'asse scatta su. Poi un secondo cartello, "E POI ARRIVO' LA TORTA.",
-- e una torta alla panna vola tutta a scatti, accelerata, dritta su di lui: "SPLAT!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CARD = Color3.fromRGB(20, 20, 20)
	local BORDER = Color3.fromRGB(235, 235, 230)
	local WOOD = Color3.fromRGB(150, 140, 125)
	local CREAM = Color3.fromRGB(250, 250, 245)

	local function comedy(ps, item)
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
		local cG = item.colors[1] or Color3.fromRGB(150, 150, 150)
		local c = G.fxColor(item.fx, BORDER)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.8
		local C = P + d * 3 + side * 4
		local frame = S.part({ size = Vector3.new(6.4, 3.6, 0.2), color = BORDER, life = L })
		local card = S.part({ size = Vector3.new(6, 3.2, 0.25), color = CARD, life = L })
		local plank = S.part({ size = Vector3.new(1, 0.25, 6), color = WOOD, mat = "Wood", life = L })
		local st = { y = 12, plank = 0 }
		local face = CFrame.lookAt(C, C - d)
		S.loop(function(dt, t)
			if not card.Parent then
				return false
			end
			-- tutto a scatti, come una pellicola vecchia: 8 pose al secondo
			local jy = math.floor(st.y * 2) / 2
			local cf = face * CFrame.new(0, 4 + jy, 0) * CFrame.Angles(0, 0, (math.floor(t * 8) % 2) * 0.03)
			frame.CFrame = cf * CFrame.new(0, 0, 0.05)
			card.CFrame = cf
			plank.CFrame = CFrame.lookAt(P + UP * 0.15 - d * 2.5, P + UP * 0.15 + d) * CFrame.new(0, 0, -2.5) * CFrame.Angles(st.plank, 0, 0) * CFrame.new(0, 0, -0.1)
			return true
		end, L)
		S.show("tint", e.model or P, { c = cG, dur = 3 })
		S.show("glyphs", C + UP * 8, { tx = "♪", c = BORDER, n = 4 })
		S.say(C + UP * 9, "PLIN PLON~", BORDER, 0.7)
		S.anim(0.4, function(a)
			st.y = 12 * (1 - a)
		end)
		S.seq({
			{ 0.4, function()
				S.say(card, "INTANTO, IN ARENA...", BORDER, 0.7)
			end },
			{ 1.0, function()
				S.say(card, "OCCHIO ALL'ASSE!", BORDER, 0.7)
				S.warn(P, 3, 0.6, c)
			end },
			{ 1.6, function()
				if not u.alive then
					return
				end
				S.anim(0.12, function(a)
					st.plank = -a * 1.1
				end)
				S.show("label", P + UP * 6, { tx = "TOC!", c = BORDER, size = 1.1 })
				S.hit(u, P, 3, 6 * k, { knock = 4, stun = 0.6, fx = item.fx, bag = bag })
			end },
			{ 1.9, function()
				S.anim(0.2, function(a)
					st.plank = -1.1 * (1 - a)
				end)
				S.say(card, "E POI ARRIVO' LA TORTA.", BORDER, 0.9)
				local Q = S.ground(e.alive and G.pos(e) or P)
				S.warn(Q, 3.5, 0.8, c)
				local tin = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 2.4, 2.4), color = Color3.fromRGB(200, 200, 205), mat = "Metal", life = 1.5 })
				local cream = S.part({ shape = "Ball", size = Vector3.new(1.2, 2.2, 2.2), color = CREAM, life = 1.5 })
				local from = C + UP * 2 - side * 9
				-- volo accelerato a scatti
				S.anim(0.8, function(a)
					local s = math.floor(a * 8) / 8
					local p = from:Lerp(Q + UP * 2.5, s) + UP * math.sin(s * math.pi) * 3
					if tin.Parent then
						tin.CFrame = CFrame.new(p) * CFrame.Angles(0, 0, math.pi / 2)
						cream.CFrame = CFrame.new(p + UP * 0.3) * CFrame.Angles(0, 0, math.pi / 2)
					end
				end, function()
					if not u.alive then
						return
					end
					S.show("label", Q + UP * 6, { tx = "SPLAT!", c = CREAM, size = 1.3 })
					S.show("props", Q + UP * 2, { c = CREAM, n = 8, mode = "ball" })
					S.hit(u, Q, 3.5, 9 * k, { knock = 12, stun = 0.5, fx = item.fx, bag = bag })
					local _, list = S.hit(u, Q, 3.5, 0, { knock = 0, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 2)
					end
					S.remove(tin)
					S.remove(cream)
				end)
			end },
			{ 3.0, function()
				S.say(card, "FINE", BORDER, 0.6)
				S.anim(0.4, function(a)
					st.y = 12 * a
				end)
				S.fade(plank, 0.5)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.25, function()
				comedy(ps, item)
			end, "film muto")
		end,
	}
end
