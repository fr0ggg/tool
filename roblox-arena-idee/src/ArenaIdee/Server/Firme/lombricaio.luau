-- LOMBRICAIO (stella Q, summon): i lombrichini rosa escono dalla cassetta e si arrampicano sui nemici come
-- sempre. Ogni tanto pero' uno di loro fa la FIONDA DI SE STESSO: pianta la coda nella terra, "TIENIMI!", e
-- si allunga all'indietro come un elastico, sempre piu' sottile e teso ("TIRA... TIRA...", il cerchio sul
-- nemico e' l'avviso). Poi molla la presa: "SPROING!", schizza dritto sul nemico come un elastico lanciato
-- e lo spinge via. Torna di colpo a forma di lombrico, tutto contento: "RIFACCIAMO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(240, 140, 150)
	local SOIL = Color3.fromRGB(110, 75, 50)

	-- l'elastico-lombrico fra due punti (sempre piu' sottile quanto piu' e' teso)
	local function band(p, a, b)
		local len = (b - a).Magnitude
		if len < 0.05 then
			p.Transparency = 1
			return
		end
		p.Transparency = 0
		local w = math.clamp(0.9 - len * 0.07, 0.3, 0.9)
		p.Size = Vector3.new(w, w, len)
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function sling(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local c = G.fxColor(item.fx, cP)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			return false
		end
		local back = S.ground(A - d * 5)
		local L = 2.2
		S.hold(me, L)
		local hole = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), cf = CFrame.new(A + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), color = item.colors[2] or SOIL, life = L })
		local strip = S.part({ size = Vector3.new(0.9, 0.9, 1), color = cP, mat = "SmoothPlastic", life = L })
		local st = { tip = A, on = true }
		S.loop(function()
			if not strip.Parent then
				return false
			end
			if not me.alive then
				strip.Transparency = 1
				return false
			end
			if st.on then
				band(strip, A + UP * 0.5, st.tip + UP * 0.5)
			else
				strip.Transparency = 1
			end
			return true
		end, L)
		S.say(me.model, "TIENIMI!", cP, 0.5)
		S.warn(P, 2.8, 0.9, c)
		S.anim(0.75, function(a)
			if me.alive then
				st.tip = A:Lerp(back, S.ease.out(a))
				me.pos = st.tip
				me.facing = d
			end
		end, function()
			if me.alive then
				S.say(me.model, "TIRA... TIRA...", cP, 0.4)
			end
		end)
		G.after(0.9, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", back + UP * 4, { tx = "SPROING!", c = cP, size = 1.1 })
			local seen = {}
			local last = back
			local goal = P + d * 1.5
			S.anim(0.25, function(a)
				if not me.alive then
					return
				end
				local q = back:Lerp(goal, a) + UP * math.sin(a * math.pi) * 1.2
				S.sweep(me, last, q, 2.2, 5 * k, { knock = 16, up = 6, fx = item.fx, bag = rec }, seen)
				last = q
				st.tip = q
				me.pos = S.ground(q)
				me.hover = math.sin(a * math.pi) * 1.2
			end, function()
				me.hover = 0
				st.on = false
				if not me.alive then
					return
				end
				S.hit(me, goal, 2.8, 5 * k, { knock = 16, up = 6, fx = item.fx, bag = rec, skip = seen })
				S.show("ring", goal + UP * 0.5, { c = c, r = 3, n = 1 })
				S.say(me.model, "RIFACCIAMO!", cP, 0.6)
				S.fade(hole, 0.4)
			end)
		end, "lombricaio")
		return true
	end

	return {
		onUnit = function(u, rec)
			rec._lombN = (rec._lombN or 0) + 1
			u.special = {
				every = 6 + (rec._lombN % 3),
				range = 22,
				pause = 2.2,
				fn = function(me, t)
					return sling(me, t, rec)
				end,
			}
		end,
	}
end
