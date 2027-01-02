-- COMPRESSORE (stella I, forza): il getto d'aria che soffia via resta. Al primo uso e poi ogni tre
-- accanto a te spunta il manometro: la lancetta sale tremando verso il rosso, "PRESSIONE...", mentre
-- sul nemico si accende il cerchio d'avviso. A fondo scala il compressore spara tre ANELLI D'ARIA uno
-- dopo l'altro, "PUFF! PUFF!", sempre piu' larghi: il terzo e' enorme e lo spazza via, "BOOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local AIR = Color3.fromRGB(225, 240, 255)
	local NB = 6

	local function rings(ps, item, w)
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
		local cR = item.colors[1] or Color3.fromRGB(210, 40, 40)
		local cA = G.fxColor(item.fx, AIR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.clamp((P - G.pos(u)).Magnitude + 6, 14, 34)
		-- il manometro: quadrante bianco, bordo rosso, lancetta
		local G0 = G.pos(u) + side * 2.2 + UP * 3.5
		local face = CFrame.lookAt(G0, G0 - d)
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 2.6, 2.6), color = cR, mat = "Metal", life = 2.6, cf = face * CFrame.Angles(0, math.pi / 2, 0) })
		local dial = S.part({ shape = "Cylinder", size = Vector3.new(0.35, 2.2, 2.2), color = Color3.fromRGB(250, 250, 245), life = 2.6, cf = face * CFrame.Angles(0, math.pi / 2, 0) })
		local needle = S.part({ size = Vector3.new(0.12, 1, 0.12), color = Color3.fromRGB(220, 30, 30), neon = true, life = 2.6 })
		local st = { ang = -2.2 }
		S.loop(function(dt, t)
			if not needle.Parent then
				return false
			end
			local a = st.ang + math.sin(t * 40) * 0.06
			needle.CFrame = face * CFrame.new(0, 0, -0.3) * CFrame.Angles(0, 0, -a) * CFrame.new(0, 0.45, 0)
			return true
		end, 2.6)
		S.say(rim, "PRESSIONE...", cR, 0.8)
		S.warn(P, 4, 1, cA)
		S.anim(0.8, function(a)
			st.ang = -2.2 + 4.4 * S.ease.inOut(a)
		end)
		local function fire(i)
			G.after(0.8 + (i - 1) * 0.25, function()
				if not u.alive then
					return
				end
				local big = i == 3
				local o = G.pos(u) + d * 1.5 + UP * 0.5
				local balls = {}
				for j = 1, NB do
					balls[j] = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8) * (big and 1.5 or 1), color = cA, transp = 0.35, life = 0.7 })
				end
				local seen, last = {}, o
				local dmg = big and 5 or 3
				local opts = { knock = big and 48 or 16, up = big and 10 or 0, fx = item.fx, bag = w }
				S.show("label", o + UP * 3, { tx = big and "BOOF!" or "PUFF!", c = cA, size = big and 1.3 or 0.8 })
				S.anim(0.45, function(a)
					local c = o + d * dist * a
					local r = (1.4 + 2.4 * a) * sz * (big and 1.4 or 1)
					for j = 1, NB do
						local ang = j / NB * math.pi * 2 + a * 3
						if balls[j].Parent then
							balls[j].CFrame = CFrame.new(c + side * math.cos(ang) * r + UP * (1.5 + math.sin(ang) * r))
						end
					end
					S.sweep(u, last, c, r, dmg * k, opts, seen)
					last = c
				end, function()
					for j = 1, NB do
						S.remove(balls[j])
					end
				end)
			end, "compressore anello")
		end
		for i = 1, 3 do
			fire(i)
		end
		G.after(1.6, function()
			st.ang = -2.2
			S.show("smoke", G0, { c = cA, n = 4 })
			for _, p in ipairs({ rim, dial, needle }) do
				S.fade(p, 0.4)
			end
		end, "compressore fine")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			rings(ps, item, w)
		end,
	}
end
