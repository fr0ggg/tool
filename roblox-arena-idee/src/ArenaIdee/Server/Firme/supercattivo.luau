-- SUPERCATTIVO (stella D, creatura): il cattivo spara il suo raggio malvagio come sempre. Ogni tanto accanto a
-- lui spunta un leggio con un grosso pulsante rosso: "MUAHAHA!", lo premi (si schiaccia) e sotto il nemico
-- si apre una botola a due ante (cerchio d'avviso prima). Chi ci casca prende la botta; poi dal cielo
-- cala una gabbia sul punto dove si trova il nemico in quel momento (altro avviso) e lo chiude dentro.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 30, 40)
	local IRON = Color3.fromRGB(70, 70, 80)
	local DARK = Color3.fromRGB(20, 15, 25)

	local function scheme(u, t, rec)
		if not (u and u.alive and u.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		S.hold(u, 1.2)
		local evil = G.fxColor(item.fx, item.colors[1] or Color3.fromRGB(150, 60, 200))
		-- il leggio col pulsante
		local dir = G.flatDir(G.pos(u), G.pos(t))
		u.facing = dir
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local bp = S.ground(G.pos(u) + side * 2.5 + dir * 1.5)
		local stand = S.part({ shape = "Cylinder", size = Vector3.new(3, 1, 1), cf = CFrame.new(bp + UP * 1.5) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, life = 3 })
		local button = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 1.2, 1.2), color = RED, neon = true, life = 3 })
		S.anim(0.6, function(a)
			if button.Parent then
				local press = (a > 0.8) and 0.25 or 0
				button.CFrame = CFrame.new(bp + UP * (3.2 - press)) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		S.say(u.model, "MUAHAHA!", evil, 1.2)
		S.fade(stand, 2.8)
		S.fade(button, 2.8)
		-- 1) la botola: mira bloccata, avviso 0,7 s, poi le ante si spalancano verso il basso
		local p = S.ground(G.pos(t))
		S.warn(p, 3, 0.7, RED)
		G.after(0.7, function()
			if not (u.alive and S.alive(rec)) then
				return
			end
			S.show("label", bp + UP * 5, { tx = "CLICK!", c = RED })
			local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 5.5, 5.5), cf = CFrame.new(p + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = DARK, life = 1.6 })
			S.fade(hole, 1.5)
			for i = 1, 2 do
				local sgn = (i == 1) and -1 or 1
				local flap = S.part({ size = Vector3.new(2.6, 0.2, 5), color = IRON, mat = "DiamondPlate", life = 1.4 })
				local hinge = CFrame.new(p + UP * 0.1 + side * sgn * 2.6) * CFrame.lookAt(Vector3.new(), dir)
				S.anim(0.3, function(a)
					if flap.Parent then
						flap.CFrame = hinge * CFrame.Angles(0, 0, sgn * math.rad(95) * S.ease.out(a)) * CFrame.new(-sgn * 1.3, 0, 0)
					end
				end)
			end
			S.fx("pit", { pos = p, r = 3 })
			S.hit(u, p, 3, 6 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
		end, "supercattivo")
		-- 2) la gabbia dal cielo sul punto dove il nemico e' adesso
		G.after(1.3, function()
			if not (u.alive and t.alive and S.alive(rec)) then
				return
			end
			local q = S.ground(G.pos(t))
			S.warn(q, 3, 0.8, evil)
			S.say(q + UP * 3, "NON SCAPPI!", evil, 0.8)
			local bars = {}
			for i = 1, 6 do
				bars[i] = S.part({ size = Vector3.new(0.3, 6, 0.3), color = IRON, mat = "Metal", life = 3.2 })
			end
			local roof = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 6, 6), color = IRON, mat = "Metal", life = 3.2 })
			local function place(y)
				for i = 1, 6 do
					local ang = i * math.pi / 3
					bars[i].CFrame = CFrame.new(q + Vector3.new(math.cos(ang) * 2.8, y + 3, math.sin(ang) * 2.8))
				end
				roof.CFrame = CFrame.new(q + UP * (y + 6)) * CFrame.Angles(0, 0, math.pi / 2)
			end
			S.anim(0.8, function(a)
				place(30 * (1 - a * a))
			end, function()
				S.fx("thud", { pos = q, r = 3 })
				S.show("label", q + UP * 7, { tx = "CLANG!", c = IRON })
				if u.alive then
					local _, list = S.hit(u, q, 3, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "stun", 1.5, 1, u)
					end
				end
				G.after(1.6, function()
					for i = 1, 6 do
						S.fade(bars[i], 0.3)
					end
					S.fade(roof, 0.3)
				end, "supercattivo")
			end)
		end, "supercattivo")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 40,
				pause = 1.4,
				fn = function(me, t)
					return scheme(me, t, rec)
				end,
			}
		end,
	}
end
