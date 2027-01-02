-- MATTARELLO (stella H, melee): le mattarellate normali fanno volare come sempre. Al primo colpo e poi
-- ogni quarto, sul nemico cade una sfoglia di pasta gialla (l'avviso) che gli incolla i piedi:
-- "IMPASTATO!". Poi arriva rotolando un mattarello gigante che la spiana: "SPIANA!" all'andata, e al
-- ritorno "E RIPASSA!" lo sbatte via. Alla fine la sfoglia si arrotola da sola e sparisce in una nuvola di farina.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOUGH = Color3.fromRGB(240, 215, 150)
	local FLOUR = Color3.fromRGB(250, 248, 240)

	local function roll(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local cW = item.colors[1] or Color3.fromRGB(215, 175, 120)
		local c = G.fxColor(item.fx, cW)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local W, L = 8 * sz, 12
		-- la sfoglia cade dall'alto
		local sheet = S.part({ size = Vector3.new(W, 0.2, L), cf = S.face(P + UP * 7, d), color = DOUGH, mat = "Sand", life = 3.1 })
		S.anim(0.5, function(a)
			if sheet.Parent then
				sheet.CFrame = S.face(P + UP * (0.1 + 7 * (1 - a * a)), d)
			end
		end)
		S.warn(P, 4, 0.9, c)
		-- il mattarello: cilindro di traverso con i due manici
		local pin = S.part({ shape = "Cylinder", size = Vector3.new(W + 1, 2.2, 2.2), color = cW, mat = "Wood", transp = 1, life = 2.9 })
		local hd = {}
		for i = 1, 2 do
			hd[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.8, 0.8), color = Color3.fromRGB(150, 100, 60), mat = "Wood", transp = 1, life = 2.9 })
		end
		local function put(p, ang)
			if not pin.Parent then
				return
			end
			local cf = S.face(p, d) * CFrame.Angles(ang, 0, 0)
			pin.CFrame = cf
			for i = 1, 2 do
				hd[i].CFrame = cf * CFrame.new((i == 1 and -1 or 1) * (W / 2 + 1.4), 0, 0)
			end
		end
		local A = P - d * (L / 2 + 1) + UP * 1.3
		local B = P + d * (L / 2 + 1) + UP * 1.3
		local function pass(from, to, dmg, opts, txt)
			local seen = {}
			local prev = from
			S.show("label", P + UP * 6, { tx = txt, c = c, size = 1.1 })
			S.anim(0.45, function(a)
				local cur = from:Lerp(to, S.ease.inOut(a))
				put(cur, (cur - A).Magnitude / 1.1 * ((to - from):Dot(d) > 0 and -1 or 1))
				S.sweep(u, cur - side * (W / 2), cur + side * (W / 2), 1.3 + (cur - prev).Magnitude, dmg, opts, seen)
				prev = cur
			end)
		end
		S.seq({
			{ 0.55, function()
				S.fx("thud", { pos = P, r = 3 })
				S.show("smoke", P + UP, { c = FLOUR, n = 4 })
				S.say(sheet, "IMPASTATO!", c, 0.8)
				local n, list = S.hit(u, P, 3.5, 2 * k, { knock = 0, fx = item.fx, bag = w })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.3, 1, u)
				end
				pin.Transparency = 0
				hd[1].Transparency = 0
				hd[2].Transparency = 0
				put(A, 0)
			end },
			{ 0.9, function()
				if u.alive then
					pass(A, B, 6 * k, { knock = 0, stun = 0.3, fx = item.fx, bag = w }, "SPIANA!")
				end
			end },
			{ 1.5, function()
				if u.alive then
					pass(B, A, 6 * k, { knock = 30, up = 8, fx = item.fx, bag = w }, "E RIPASSA!")
				end
			end },
			-- la sfoglia si arrotola e sparisce
			{ 2.05, function()
				S.fade(pin, 0.3)
				S.fade(hd[1], 0.3)
				S.fade(hd[2], 0.3)
				S.anim(0.5, function(a)
					if sheet.Parent then
						local l = L * (1 - a) + 0.5
						sheet.Size = Vector3.new(W, 0.2 + a * 1.2, l)
						sheet.CFrame = S.face(P - d * (L - l) / 2 + UP * (0.1 + a * 0.6), d)
					end
				end, function()
					S.fx("poof", { pos = P - d * L / 2, r = 3, c = FLOUR })
					S.remove(sheet)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return
			end
			roll(ps, item, w)
		end,
	}
end
