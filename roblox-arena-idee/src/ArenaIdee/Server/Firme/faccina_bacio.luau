-- FACCINA COL BACIO (stella O, shoot): i baci volanti restano. Al primo colpo e poi ogni quarto ti spunta
-- accanto una faccina che arriccia le labbra e soffia un cuoricino: "CIU'!". Il cuoricino rimbalza verso il
-- nemico come una pallina, "BOING! BOING!", e lo raggiunge (il cerchio rosa e' l'avviso). Li' si gonfia in
-- una grande BOLLA a cuore che lo chiude dentro e lo solleva un pochino, tutto incantato... "SMACK!": la
-- bolla scoppia in una pioggia di cuoricini.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 70)
	local PINK = Color3.fromRGB(255, 120, 175)
	local LIGHT = Color3.fromRGB(255, 190, 220)

	local function blow(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(e))
		local O = S.ground(G.pos(u))
		local d = G.flatDir(O, P)
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local ok, face = pcall(S.model, item, { height = 2.2 })
		if ok and face then
			S.place(face, CFrame.lookAt(O + side * 2.4 + UP * 4, O + side * 2.4 + UP * 4 + d))
			S.say(face, "CIU'!", cP, 0.6)
			S.fade(face, 1.2)
		end
		-- il cuoricino: due palline e un quadrato girato
		local hp = {
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.6), color = cP, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(1, 1, 0.6), color = cP, life = L }),
			S.part({ size = Vector3.new(0.9, 0.9, 0.55), color = cP, life = L }),
		}
		local bub = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LIGHT, mat = "Glass", transp = 1, life = L })
		local st = { pos = O + side * 2.4 + UP * 3.6, sc = 1, bub = 0, lift = 0 }
		S.loop(function(dt, t)
			if not hp[1].Parent then
				return false
			end
			local q = st.pos
			local s = st.sc * (1 + math.max(0, math.sin(t * 12)) * 0.12)
			local cf = CFrame.lookAt(q, q - d)
			hp[1].Size = Vector3.new(1, 1, 0.6) * s
			hp[2].Size = hp[1].Size
			hp[3].Size = Vector3.new(0.9, 0.9, 0.55) * s
			hp[1].CFrame = cf * CFrame.new(-0.3 * s, 0.22 * s, 0)
			hp[2].CFrame = cf * CFrame.new(0.3 * s, 0.22 * s, 0)
			hp[3].CFrame = cf * CFrame.new(0, -0.12 * s, 0) * CFrame.Angles(0, 0, math.pi / 4)
			if st.bub > 0 then
				bub.Transparency = 1 - 0.55 * st.bub
				bub.Size = Vector3.new(1, 1, 1) * (1 + 6.5 * st.bub)
				bub.CFrame = CFrame.new(P + UP * (2.5 + st.lift))
			end
			return true
		end, L)
		-- rimbalza fino al nemico: tre balzi
		S.warn(P, 4, 1.5, c)
		local hops = { O + (P - O) * 0.35, O + (P - O) * 0.7, P - d * 0.5 }
		for i = 1, 3 do
			G.after(0.15 + (i - 1) * 0.35, function()
				local from = st.pos
				local to = hops[i] + UP * 0.8
				S.anim(0.33, function(a)
					st.pos = from:Lerp(to, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					S.show("label", to + UP * 2, { tx = "BOING!", c = cP, size = 0.5 })
					S.show("sparkle", to, { c = cP, n = 4 })
				end)
			end, "faccina_bacio balzo")
		end
		S.seq({
			{ 1.25, function()
				if not u.alive then
					return
				end
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(P + UP * 6.5, a)
					st.bub = a
				end)
				S.say(P + UP * 5, "CHE CARINO...", cP, 0.9)
			end },
			{ 1.65, function()
				if not u.alive then
					return
				end
				local _, list = S.hit(u, P, 4, 4 * k, { knock = 0, up = 8, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "charm", 1.5, 1, u)
				end
				S.show("glyphs", P + UP * 3, { tx = "♥", c = cP, n = 6, mode = "orbit" })
				S.warn(P, 4.5, 0.6, c)
				S.anim(0.6, function(a)
					st.lift = a * 1.5
					st.sc = 1 + a * 0.5
				end)
			end },
			{ 2.3, function()
				for i = 1, 3 do
					S.remove(hp[i])
				end
				S.remove(bub)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SMACK!", c = cP, size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cP, c2 = LIGHT, n = 20, r = 4 })
				S.show("glyphs", P + UP * 4, { tx = "♥", c = cP, n = 10, mode = "burst" })
				S.hit(u, P, 4.5, 7 * k, { knock = 14, fx = item.fx, bag = w })
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.kissT or 0) then
				return
			end
			w.kissT = G.now() + 3
			G.after(0.1, function()
				blow(ps, item, w)
			end, "faccina_bacio")
		end,
	}
end
