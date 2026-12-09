-- XILOFONO (stella F, arma): il ventaglio di note normale resta. Al primo colpo e poi ogni sesto, "SCALA!":
-- per terra davanti a te si stendono sette barre colorate, come una strada di tasti (ognuna si accende
-- prima che arrivi la nota: l'avviso). Un martelletto gigante corre saltellando da una barra all'altra,
-- DO RE MI FA SOL LA SI: ogni barra che suona rimbalza e sbalza chi c'e' sopra. L'ultima nota, il DO
-- acuto, fa "DIIING!" con un'onda che fa ballare tutti attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local NOTES = { "DO", "RE", "MI", "FA", "SOL", "LA", "SI" }
	local RAINBOW = {
		Color3.fromRGB(235, 60, 60), Color3.fromRGB(245, 140, 40), Color3.fromRGB(250, 220, 50),
		Color3.fromRGB(80, 200, 90), Color3.fromRGB(60, 170, 235), Color3.fromRGB(80, 90, 220), Color3.fromRGB(170, 80, 210),
	}
	local STEP = 0.17

	local function scale(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local gap = 2.4 * math.clamp(item.size or 1, 0.8, 1.3)
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		S.say(u.model, "SCALA!", RAINBOW[3], 0.8)
		-- le barre: una dopo l'altra, sempre piu' corte (come un vero xilofono)
		local bars, spots = {}, {}
		for i = 1, 7 do
			spots[i] = S.ground(G.pos(u) + dir * (4 + i * gap))
			local col = RAINBOW[i]
			bars[i] = S.part({ size = Vector3.new(5.2 - i * 0.35, 0.4, 1.6), cf = S.face(spots[i] + UP * 0.2, dir), color = col, mat = "Wood", life = 2.6 })
			S.warn(spots[i], 2.4, 0.5 + i * STEP, col)
		end
		S.warn(spots[7], 5, 0.5 + 7 * STEP, RAINBOW[7])
		-- il martelletto: manico + testa a palla
		local stick = S.part({ size = Vector3.new(0.3, 0.3, 3), color = Color3.fromRGB(150, 110, 70), life = 2.4 })
		local head = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = item.colors[1] or RAINBOW[1], life = 2.4 })
		local function mallet(p, lift)
			local top = p + UP * (1 + lift) - side * 2.6
			local tip = p + UP * (0.9 + lift * 0.5)
			if stick.Parent then
				stick.CFrame = CFrame.lookAt((top + tip) / 2, tip)
				head.CFrame = CFrame.new(tip)
			end
		end
		mallet(spots[1], 3)
		local seen = {}
		for i = 1, 7 do
			G.after(0.5 + i * STEP - 0.12, function()
				if not u.alive then
					return
				end
				local from = spots[math.max(1, i - 1)]
				S.anim(0.12, function(a)
					mallet(from:Lerp(spots[i], a), 3 * (1 - a) + 0.2)
				end)
			end)
			G.after(0.5 + i * STEP, function()
				if not u.alive then
					return
				end
				local bar = bars[i]
				if bar.Parent then
					S.anim(0.25, function(a)
						if bar.Parent then
							bar.CFrame = S.face(spots[i] + UP * (0.2 + math.sin(a * math.pi) * 1.2), dir)
						end
					end)
				end
				S.show("label", spots[i] + UP * 3.5, { tx = NOTES[i], c = RAINBOW[i], size = 0.7 })
				if i < 7 then
					local _, got = S.hit(u, spots[i], 2.4, 3 * k, { knock = 6, up = 14, fx = item.fx, bag = w, skip = seen })
					for j = 1, #(got or {}) do
						seen[got[j].u] = true
					end
				else
					S.show("label", spots[7] + UP * 6, { tx = "DIIING!", c = Color3.new(1, 1, 1), size = 1.4 })
					S.show("ring", spots[7], { c = RAINBOW[7], c2 = RAINBOW[1], r = 5, n = 3 })
					S.show("glyphs", spots[7] + UP * 2, { tx = "~", c = RAINBOW[5], n = 10, mode = "burst", dur = 0.8 })
					local _, list = S.hit(u, spots[7], 5, 6 * k, { knock = 45, up = 20, fx = item.fx, bag = w })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1, 1, u)
					end
				end
			end, "xilofono nota " .. i)
		end
		G.after(1.9, function()
			for i = 1, 7 do
				if bars[i].Parent then
					S.fade(bars[i], 0.4)
				end
			end
			S.fade(stick, 0.3)
			S.fade(head, 0.3)
		end, "xilofono fine")
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 6 ~= 1 then
				return false
			end
			return scale(ps, item, w)
		end,
	}
end
