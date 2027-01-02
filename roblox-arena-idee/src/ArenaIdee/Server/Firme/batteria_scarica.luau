-- BATTERIA SCARICA (stella O, aura): la zona scarica che fa trascinare i nemici resta. In piu' accanto al
-- nemico casca una BATTERIA rossa all'uno per cento che lampeggia: "1%... HO FAME!". Sopra la testa del
-- nemico compare la sua barra d'energia verde e la batteria ci infila una CANNUCCIA gigante (il cerchio e'
-- l'avviso): "SLURP! SLURP!", la barra si svuota tacca per tacca e lui rallenta, mentre la batteria si
-- riempie di verde. "100%! CHE BONTA'!": salta in aria tutta contenta e gli ricade sopra, "TUMP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(235, 40, 40)
	local GREEN = Color3.fromRGB(70, 230, 90)
	local BLACK = Color3.fromRGB(35, 35, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function drink(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cD = item.colors[2] or BLACK
		local c = G.fxColor(item.fx, item.colors[1] or RED)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P + side * 4.5
		local BAR = P + UP * 8
		local L = 3.6
		local body = S.part({ size = Vector3.new(2.6, 5, 2.6), color = cD, life = L })
		local cap = S.part({ size = Vector3.new(1.2, 0.6, 1.2), color = cD, life = L })
		local fill = S.part({ size = Vector3.new(2, 0.2, 0.12), color = RED, neon = true, life = L })
		local frame = S.part({ size = Vector3.new(5.6, 1.6, 0.3), cf = CFrame.lookAt(BAR, BAR - d), color = WHITE, transp = 1, life = L })
		local straw = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = WHITE, transp = 1, life = L })
		local tacche = {}
		for i = 1, 4 do
			tacche[i] = S.part({ size = Vector3.new(1.1, 1.1, 0.4), cf = CFrame.lookAt(BAR, BAR - d) * CFrame.new((i - 2.5) * 1.3, 0, -0.2), color = GREEN, neon = true, transp = 1, life = L })
		end
		local all = { body, cap, fill, frame, straw }
		-- y = altezza della batteria, lvl = carica (0..1), straw = cannuccia (0..1), at = dove sta
		local st = { y = 16, lvl = 0.02, straw = 0, at = B }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local p = st.at + UP * st.y
			body.CFrame = CFrame.lookAt(p + UP * 2.5, p + UP * 2.5 - d)
			cap.CFrame = CFrame.new(p + UP * 5.3)
			local h = 0.15 + 4.3 * st.lvl
			local blink = (st.lvl < 0.1 and math.sin(t * 14) > 0) and 0.7 or 0
			fill.Size = Vector3.new(2, h, 0.12)
			fill.CFrame = CFrame.lookAt(p + UP * (0.35 + h / 2) - d * 1.32, p + UP * (0.35 + h / 2) - d * 2)
			fill.Color = RED:Lerp(GREEN, st.lvl)
			fill.Transparency = blink
			if st.straw > 0 then
				local a = p + UP * 5.5
				local b = a:Lerp(BAR - UP * 0.8, st.straw)
				local len = math.max(0.2, (b - a).Magnitude)
				straw.Size = Vector3.new(len, 0.5, 0.5)
				straw.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return u.alive
		end, L)
		S.anim(0.35, function(a)
			st.y = 16 * (1 - a * a)
		end, function()
			S.show("smoke", B, { c = cD, n = 4 })
			S.say(body, "1%... HO FAME!", RED, 0.9)
		end)
		S.seq({
			{ 0.5, function()
				frame.Transparency = 0.3
				for i = 1, 4 do
					tacche[i].Transparency = 0
				end
				straw.Transparency = 0
				S.anim(0.3, function(a)
					st.straw = a
				end)
				S.warn(P, 4, 1.9, c)
			end },
			{ 2.2, function()
				S.anim(0.3, function(a)
					st.straw = 1 - a
				end)
				S.show("label", B + UP * 8, { tx = "100%! CHE BONTA'!", c = GREEN, size = 1 })
				S.show("sparkle", B + UP * 3, { c = GREEN, n = 6 })
			end },
			{ 2.45, function()
				S.warn(P, 3.8, 0.7, c)
				local from = st.at
				S.anim(0.7, function(a)
					st.at = from:Lerp(P, a)
					st.y = 9 * 4 * a * (1 - a)
				end)
			end },
			{ 3.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "TUMP!", c = GREEN, size = 1.4 })
				S.shake(P, 0.5)
				S.hit(u, P, 3.8, 8 * k, { knock = 12, up = 10, fx = item.fx, bag = bag })
			end },
			{ 3.3, function()
				for i = 1, #all do
					S.fade(all[i], 0.3)
				end
			end },
		})
		for i = 1, 4 do
			G.after(1.1 + (i - 1) * 0.3, function()
				if not u.alive then
					return
				end
				local tq = tacche[5 - i]
				if tq.Parent then
					S.fade(tq, 0.15)
				end
				S.show("label", BAR + UP * 2, { tx = "SLURP!", c = c, size = 0.6 + i * 0.1 })
				S.anim(0.3, function(a)
					st.lvl = 0.02 + 0.98 * ((i - 1) + a) / 4
				end)
				S.hit(u, P, 4, 2 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
			end, "batteria slurp")
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				drink(ps, item)
			end, "batteria_scarica")
		end,
	}
end
