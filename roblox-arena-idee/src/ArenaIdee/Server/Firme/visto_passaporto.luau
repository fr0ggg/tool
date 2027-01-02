-- VISTO (stella P, melee): le timbrate che lasciano il nemico fermo come un documento restano. Al primo
-- colpo e poi ogni quattro sopra la tua testa si apre il libretto del passaporto, una pagina fa "FRRR!" e
-- se ne stacca un VISTO ADESIVO gigante, "SCRRR!", che vola e s'incolla per terra sotto il nemico tenendolo
-- appiccicato (il riquadro e' l'avviso). Dall'alto scende il timbrone col manico, trema... "TUMP!":
-- "VIDIMATO!". Poi l'adesivo si gira e mostra la meta: "BENVENUTO A ISOLA DEI CALZINI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COVER = Color3.fromRGB(120, 30, 40)
	local PAPER = Color3.fromRGB(235, 240, 215)
	local INK = Color3.fromRGB(110, 60, 170)
	local WOOD = Color3.fromRGB(95, 60, 35)

	local function visa(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 40)
		if not (e and u.root) then
			return
		end
		w.vistoT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or COVER
		local cW = item.colors[2] or WOOD
		local c = G.fxColor(item.fx, INK)
		local L = 3.2
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		-- il libretto sopra la testa: due copertine che si aprono come un libro
		local coverL = S.part({ size = Vector3.new(2, 0.2, 2.8), color = cR, mat = "Fabric", life = 1.4 })
		local coverR = S.part({ size = Vector3.new(2, 0.2, 2.8), color = cR, mat = "Fabric", life = 1.4 })
		local st = { open = 0 }
		S.loop(function(dt, t)
			if not (coverL.Parent and u.alive and u.root) then
				return false
			end
			local base = S.face(G.pos(u) + UP * 6, d) * CFrame.Angles(0, math.pi / 2, 0)
			local a = st.open * 1.3
			coverL.CFrame = base * CFrame.Angles(0, 0, a) * CFrame.new(-1, 0, 0)
			coverR.CFrame = base * CFrame.Angles(0, 0, -a) * CFrame.new(1, 0, 0)
			return true
		end, 1.4)
		S.anim(0.3, function(a)
			st.open = S.ease.back(a)
		end)
		S.say(G.pos(u) + UP * 8, "FRRR!", PAPER, 0.5)
		-- il visto adesivo: foglio con la cornice viola
		local sticker = S.part({ size = Vector3.new(5, 0.15, 3.6), color = PAPER, life = L })
		local frame = S.part({ size = Vector3.new(5.4, 0.1, 4), color = c, neon = true, life = L })
		local stamp = S.part({ size = Vector3.new(3.2, 1.2, 3.2), color = cW, mat = "Wood", transp = 1, life = L })
		local pad = S.part({ size = Vector3.new(3, 0.25, 3), color = c, transp = 1, life = L })
		local handle = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.8, 0.8), color = cW, mat = "Wood", transp = 1, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cR, transp = 1, life = L })
		local sv = { flip = 0, h = 16, shake = 0 }
		local flat = S.face(P + UP * 0.12, d)
		S.loop(function(dt, t)
			if not (sticker.Parent and u.alive) then
				return false
			end
			local top = P + UP * sv.h + Vector3.new(0, math.sin(t * 40) * sv.shake, 0)
			stamp.CFrame = S.face(top, d)
			pad.CFrame = stamp.CFrame * CFrame.new(0, -0.7, 0)
			handle.CFrame = stamp.CFrame * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			knob.CFrame = stamp.CFrame * CFrame.new(0, 3.6, 0)
			if sv.landed then
				sticker.CFrame = flat * CFrame.Angles(0, 0, sv.flip * math.pi) * CFrame.new(0, 0.05, 0)
				frame.CFrame = flat * CFrame.Angles(0, 0, sv.flip * math.pi)
			end
			return true
		end, L)
		G.after(0.3, function()
			if not u.alive then
				return
			end
			S.say(sticker, "SCRRR!", PAPER, 0.5)
			S.warn(P, 3.2, 0.95, c)
			local from = G.pos(u) + UP * 6
			S.fly(sticker, from, P + UP * 0.15, 0.45, 5, nil, 1)
			S.fly(frame, from, P + UP * 0.1, 0.45, 5, nil, 1)
		end, "visto adesivo")
		G.after(0.8, function()
			if not u.alive then
				return
			end
			sv.landed = true
			S.show("label", P + UP * 5, { tx = "APPICCICATO!", c = PAPER, size = 0.8 })
			local _, list = S.hit(u, P, 3.2, 3 * k, { knock = 0, fx = item.fx, bag = bag })
			for i = 1, #(list or {}) do
				S.status(list[i].u, "glue", 1.3)
			end
			-- il timbrone compare in alto e scende piano, tremando
			for _, p in ipairs({ stamp, pad, handle, knob }) do
				p.Transparency = 0
			end
			S.warn(P, 3.2, 0.95, Color3.fromRGB(255, 60, 60))
			S.anim(0.7, function(a)
				sv.h = 16 - 8 * S.ease.out(a)
				sv.shake = 0.15 * a
			end)
		end, "visto incollato")
		G.after(1.6, function()
			if not u.alive then
				return
			end
			S.anim(0.12, function(a)
				sv.h = 8 - 6.4 * a
			end, function()
				sv.shake = 0
				S.show("label", P + UP * 6, { tx = "TUMP!", c = c, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.5 })
				S.part({ shape = "Cylinder", size = Vector3.new(0.12, 7, 7), color = c, neon = true, transp = 0.4, cf = CFrame.new(P + UP * 0.08) * CFrame.Angles(0, 0, math.pi / 2), life = 1.2 })
				S.hit(u, P, 3.4, 9 * k, { knock = 18, up = 10, stun = 0.8, fx = item.fx, bag = bag })
				S.say(P + UP * 9, "VIDIMATO!", c, 0.8)
			end)
		end, "visto timbro")
		G.after(2.1, function()
			S.anim(0.4, function(a)
				sv.h = 1.6 + 14 * a
				sv.flip = a
			end)
			S.say(P + UP * 5, "BENVENUTO A ISOLA DEI CALZINI!", PAPER, 1)
			S.show("confetti", P + UP * 2, { c = c, c2 = PAPER, n = 10 })
		end, "visto meta")
		G.after(2.8, function()
			for _, p in ipairs({ sticker, frame, stamp, pad, handle, knob }) do
				if p.Parent then
					S.fade(p, 0.3)
				end
			end
		end, "visto via")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.vistoT or 0) then
				return
			end
			visa(ps, item, w)
		end,
	}
end
