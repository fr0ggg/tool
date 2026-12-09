-- PAPERA GONFIABILE (stella P, summon): la paperona di plastica che beccotta resta. Ogni tanto pero' fa
-- "QUA?" al nemico (cerchio giallo, l'avviso) e lui... la scambia per la MAMMA! Gli spunta un beccuccio
-- arancione, la segue in fila saltellando come un anatroccolo, "QUA! QUA! QUA!", e lei lo porta dritto a
-- una piscinetta. Lei si scansa all'ultimo, "TUFFO!": lui ci casca dentro di pancia, "SPLAF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ORANGE = Color3.fromRGB(255, 140, 30)
	local POOL = Color3.fromRGB(80, 190, 240)

	local function mamma(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cY = item.colors[1] or Color3.fromRGB(255, 220, 40)
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cY)
		S.hold(me, 3.3)
		local from = S.ground(me.pos)
		local d = G.flatDir(G.pos(t), from)
		if d.Magnitude < 0.1 then
			d = Vector3.new(1, 0, 0)
		end
		S.say(model, "QUA?", cY, 0.6)
		S.warn(S.ground(G.pos(t)), 3.5, 0.6, c)
		local L = 3.3
		local beak = S.part({ size = Vector3.new(0.9, 0.35, 1), color = cO, life = L, transp = 1 })
		local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.1, 0.1), color = POOL, mat = "Glass", transp = 0.2, life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, 0.1, 0.1), color = Color3.fromRGB(240, 90, 160), life = L })
		local st = { pool = 0, on = false }
		local Q
		S.loop(function(dt, tt)
			if not beak.Parent then
				return false
			end
			if st.on and t.alive then
				local tp = G.pos(t)
				beak.CFrame = S.face(tp + UP * 1.6, d) * CFrame.new(0, 0, -0.9)
				beak.Transparency = 0
			else
				beak.Transparency = 1
			end
			if Q then
				local r = 7 * st.pool
				rim.Size = Vector3.new(0.5, math.max(0.1, r + 0.8), math.max(0.1, r + 0.8))
				pool.Size = Vector3.new(0.6, math.max(0.1, r), math.max(0.1, r))
				rim.CFrame = CFrame.new(Q + UP * 0.2) * CFrame.Angles(0, 0, math.pi / 2)
				pool.CFrame = CFrame.new(Q + UP * 0.28) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return tt < L - 0.05
		end, L)
		G.after(0.6, function()
			if not (S.alive(rec) and me.alive and t.alive) then
				return
			end
			S.status(t, "charm", 1.4)
			st.on = true
			S.show("label", G.pos(t) + UP * 5, { tx = "MAMMA!", c = cO, size = 1 })
			S.show("sparkle", t, { c = cY, n = 6 })
		end, "papera imprinting")
		-- tre passi: lei saltella avanti, lui saltella dietro
		for i = 1, 3 do
			G.after(0.65 + (i - 1) * 0.35, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local a0 = me.pos
				local b0 = from + d * (i * 3)
				S.anim(0.3, function(a)
					me.pos = a0:Lerp(b0, a) + UP * math.sin(a * math.pi) * 1.5
				end)
				me.facing = d
				if t.alive then
					G.knock(t, d * 14 + UP * 14)
					S.show("label", G.pos(t) + UP * 4, { tx = "QUA!", c = cY, size = 0.7 })
				end
			end, "papera passo")
		end
		G.after(1.25, function()
			if not (S.alive(rec) and t.alive) then
				return
			end
			Q = S.ground(G.pos(t) + d * 2)
			S.anim(0.3, function(a)
				st.pool = S.ease.back(a)
			end)
			S.warn(Q, 5.5, 0.85, POOL)
		end, "papera piscina")
		G.after(1.75, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local a0 = me.pos
			S.anim(0.25, function(a)
				me.pos = a0 + side * 4 * a + UP * math.sin(a * math.pi) * 2
			end)
			S.say(model, "TUFFO!", cO, 0.6)
		end, "papera scansa")
		G.after(2.1, function()
			st.on = false
			if not (Q and S.alive(rec) and me.alive) then
				return
			end
			S.show("label", Q + UP * 7, { tx = "SPLAF!", c = POOL, size = 1.4 })
			S.fx("geyser", { c = POOL, pos = Q, r = 4 })
			S.hit(me, Q, 5.5, 9 * k, { knock = 8, up = 20, fx = item.fx, bag = rec })
		end, "papera splaf")
		G.after(2.8, function()
			S.fade(pool, 0.4)
			S.fade(rim, 0.4)
			S.remove(beak)
		end, "papera via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 16,
				pause = 3.3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return mamma(me, t, rec)
				end,
			}
		end,
	}
end
