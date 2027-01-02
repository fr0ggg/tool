-- IDROCANNONE (stella H, beam): il getto potentissimo spinge via tutti come sempre. Al primo uso e poi
-- uno si' e uno no il tubo fa un NODO: accanto a te si gonfia una bolla d'acqua che trema sempre di piu'
-- ("C'E' UN NODO!", barra "PRESSIONE") mentre a terra si accende la corsia davanti a te (l'avviso).
-- Poi il nodo salta, "BLOOOSH!": un muro d'acqua corre lungo la corsia, travolge chi trova e lo lascia
-- fradicio e lento. In fondo l'onda si infrange in uno spruzzo: "SPLASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FOAM = Color3.fromRGB(235, 250, 255)

	local function knot(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(70, 160, 255))
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local o = S.ground(G.pos(u))
		local L = 30
		local W = 7 * math.clamp(item.size or 1, 0.8, 1.4)
		-- la bolla del nodo si gonfia accanto a te
		local blob = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.35, life = 1.2 })
		S.anim(0.8, function(a)
			if not (blob.Parent and u.alive and u.root) then
				return
			end
			local s = 1 + a * 3.2
			local wob = math.sin(a * 50) * 0.25 * a
			blob.Size = Vector3.new(s + wob, s - wob, s + wob)
			blob.CFrame = CFrame.new(u.root.Position + side * (1.5 + s * 0.4) + UP * 0.5)
		end)
		S.say(u.model, "C'E' UN NODO!", c, 0.8)
		S.show("meter", u, { tx = "PRESSIONE", c = c, c2 = FOAM, dur = 0.7 })
		-- la corsia (avviso, mira bloccata)
		S.part({ size = Vector3.new(W, 0.1, L), color = c, neon = true, transp = 0.55, life = 0.8,
			cf = S.face(o + d * (L / 2) + UP * 0.08, d) })
		S.warn(o + d * (L - 3), 4, 0.8, c)
		G.after(0.8, function()
			if blob.Parent then
				S.show("smoke", blob.Position, { c = FOAM, n = 5, r = 1.5 })
				S.remove(blob)
			end
			if not u.alive then
				return
			end
			S.show("label", o + d * 4 + UP * 5, { tx = "BLOOOSH!", c = c, size = 1.3 })
			local wall = S.part({ size = Vector3.new(W, 3, 1.6), color = c, mat = "Glass", transp = 0.3, life = 0.9 })
			local cap = S.part({ size = Vector3.new(W, 0.6, 1), color = FOAM, transp = 0.1, life = 0.9 })
			local seen = {}
			local last = o + d * 1.5 + UP * 1.5
			S.anim(0.6, function(a)
				if not wall.Parent then
					return
				end
				local p = o + d * (1.5 + (L - 1.5) * a) + UP * 1.5
				local h = 3 + math.sin(a * math.pi) * 1.5
				wall.Size = Vector3.new(W, h, 1.6)
				wall.CFrame = S.face(p + UP * (h / 2 - 1.5), d) * CFrame.Angles(math.rad(-15), 0, 0)
				cap.CFrame = S.face(p + UP * (h - 1.3), d) * CFrame.new(0, 0, -0.4)
				if u.alive then
					S.sweep(u, last, p, W / 2, 9 * k, { knock = 60, slow = 1.5, fx = item.fx, bag = w }, seen)
				end
				last = p
			end, function()
				local endp = o + d * L
				S.show("label", endp + UP * 4, { tx = "SPLASH!", c = FOAM, size = 1 })
				S.show("smoke", endp + UP, { c = FOAM, n = 8, r = 3 })
				S.fade(wall, 0.25)
				S.fade(cap, 0.25)
			end)
		end, "idrocannone")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 2 ~= 1 then
				return
			end
			knot(ps, item, w)
		end,
	}
end
