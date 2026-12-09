-- BIDONE MANGIONE (stella N, summon): il bidone che apre il coperchio e si pappa i nemici resta. Ogni tanto
-- pero' fa il raffinato: "A TAVOLA!", si lega il tovagliolo a quadretti e tira fuori una FORCHETTONA.
-- La pianta sul nemico (cerchio = avviso), "INFILZATO!", lo alza sopra il coperchio spalancato... lo annusa,
-- "SNIFF SNIFF"... e cambia idea: "BLEAH! NON RICICLABILE!". Con la forchetta lo catapulta lontano e chiude
-- il coperchio di colpo: "CLANG!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local CHECK = Color3.fromRGB(220, 50, 50)
	local STEEL = Color3.fromRGB(205, 210, 220)

	local function dinner(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[1] or Color3.fromRGB(120, 125, 130)
		local c = G.fxColor(item.fx, Color3.fromRGB(140, 200, 70))
		S.hold(me, 3.2)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		me.facing = d
		local h = S.height(model)
		local L = 3.2
		local lid = S.lid(model, { size = Vector3.new(h * 0.8, 0.35, h * 0.8), pos = Vector3.new(0, h * 0.55, 0), color = cG })
		S.remove(lid.part, L)
		local bib = S.part({ shape = "Wedge", size = Vector3.new(h * 0.5, h * 0.4, 0.2), color = WHITE, life = L })
		local dot = S.part({ size = Vector3.new(h * 0.2, h * 0.15, 0.25), color = CHECK, life = L })
		local handle = S.part({ size = Vector3.new(0.5, 7, 0.5), color = STEEL, mat = "Metal", life = L })
		local tines = {}
		for i = 1, 3 do
			tines[i] = S.part({ size = Vector3.new(0.3, 2, 0.3), color = STEEL, mat = "Metal", life = L })
		end
		-- tip = dove sta la punta della forchetta
		local side = Vector3.new(-d.Z, 0, d.X)
		local st = { tip = me.pos + side * 3 + UP * 8 }
		S.loop(function()
			if not (handle.Parent and model.Parent) then
				return false
			end
			local cf = S.face(me.pos, d)
			bib.CFrame = cf * CFrame.new(0, h * 0.05, -h * 0.42) * CFrame.Angles(0, math.pi, math.pi)
			dot.CFrame = bib.CFrame * CFrame.new(0, -h * 0.05, 0.05)
			local tip = st.tip
			handle.CFrame = CFrame.new(tip + UP * 5.5)
			for i = 1, 3 do
				tines[i].CFrame = CFrame.new(tip + UP * 0.5 + side * (i - 2) * 0.5)
			end
			return S.alive(rec)
		end, L)
		S.say(model, "A TAVOLA!", CHECK, 0.8)
		S.show("glyphs", me.pos + UP * h, { tx = "♪", c = WHITE, n = 3, mode = "rise" })
		S.warn(P, 3.5, 1.0, c)
		local from = st.tip
		S.anim(0.6, function(a)
			st.tip = from:Lerp(P + UP * 9, S.ease.out(a))
		end)
		S.seq({
			{ 0.85, function()
				S.anim(0.15, function(a)
					st.tip = (P + UP * 9):Lerp(P + UP * 1, a * a)
				end)
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "INFILZATO!", c = STEEL, size = 1.1 })
				local n = S.hit(me, P, 3.5, 6 * k, { knock = 0, stun = 1.6, fx = item.fx, bag = rec })
				if n > 0 then
					S.status(t, "lift", 1.4, 1, me)
				end
				lid:open(0.4, 120)
				S.anim(0.5, function(a)
					st.tip = (P + UP * 1):Lerp(P + UP * 6, a)
				end)
			end },
			{ 1.5, function()
				S.say(model, "SNIFF SNIFF...", cG, 0.6)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.25, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "BLEAH! NON RICICLABILE!", c, 0.9)
				S.show("smoke", P + UP * 5, { c = Color3.fromRGB(140, 190, 70), n = 5 })
				S.hit(me, P, 4.5, 9 * k, { knock = 28, up = 22, fx = item.fx, bag = rec })
				local p0 = st.tip
				S.anim(0.25, function(a)
					st.tip = p0 + UP * 5 * a + d * 4 * a
				end)
				lid:close(0.12)
			end },
			{ 2.45, function()
				S.show("label", me.pos + UP * (h + 3), { tx = "CLANG!", c = cG, size = 1.2 })
				S.fade(handle, 0.5)
				for i = 1, 3 do
					S.fade(tines[i], 0.5)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3.2,
				next = G.now() + 0.4,
				fn = function(me, t)
					return dinner(me, t, rec)
				end,
			}
		end,
	}
end
