-- ARCHIVIO NEL CLOUD (stella O, summon): la nuvoletta piena di file vola e lancia documenti come sempre.
-- Ogni tanto pero' si ferma e dalla pancia le scivola fuori un CASSETTO da schedario: "APRO L'ARCHIVIO!".
-- Ne escono tre cartelline gialle che sbattono come becchi e volano dal nemico una dopo l'altra: ognuna
-- gli si ferma sopra la testa (cerchio d'avviso) e si chiude di scatto, "GNAP!", l'ultima "ARCHIVIATO!".
-- La nuvola richiude il cassetto soddisfatta: "BACKUP COMPLETO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 160, 175)
	local FOLDER = Color3.fromRGB(255, 205, 70)
	local NF = 3

	local function archive(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[3] or FOLDER
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(120, 200, 255))
		S.hold(me, 2.8)
		local M = me.pos
		local d = G.flatDir(M, G.pos(t))
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3
		local drawer = S.part({ size = Vector3.new(2.6, 1.3, 2.4), color = GREY, mat = "Metal", life = L })
		local handle = S.part({ size = Vector3.new(1, 0.25, 0.3), color = Color3.fromRGB(60, 60, 70), life = L })
		local fs = {}
		for i = 1, NF do
			fs[i] = {
				lo = S.part({ size = Vector3.new(1.8, 0.15, 1.5), color = cF, life = L }),
				hi = S.part({ size = Vector3.new(1.8, 0.15, 1.5), color = cF, life = L }),
				pos = nil, open = 0.2, flap = true,
			}
		end
		local st = { slide = 0 }
		S.loop(function(dt, t2)
			if not drawer.Parent then
				return false
			end
			local base = CFrame.lookAt(me.pos - UP * 1.2, me.pos - UP * 1.2 + d)
			local dc = base * CFrame.new(0, 0, -1.6 * st.slide)
			drawer.CFrame = dc
			handle.CFrame = dc * CFrame.new(0, 0, -1.3)
			for i = 1, NF do
				local f = fs[i]
				local p = f.pos or (dc * CFrame.new((i - 2) * 0.6, 0.5, 0)).Position
				local op = f.flap and (0.3 + 0.5 * math.abs(math.sin(t2 * 9 + i))) or f.open
				local cf = CFrame.lookAt(p, p + d)
				f.lo.CFrame = cf
				f.hi.CFrame = cf * CFrame.new(0, 0, 0.75) * CFrame.Angles(op * 1.4, 0, 0) * CFrame.new(0, 0.1, -0.75)
			end
			return true
		end, L)
		S.say(model, "APRO L'ARCHIVIO!", c, 0.7)
		S.anim(0.3, function(a)
			st.slide = S.ease.back(a)
		end)
		for i = 1, NF do
			local t0 = 0.35 + (i - 1) * 0.35
			G.after(t0, function()
				if not (S.alive(rec) and me.alive and t.alive) then
					return
				end
				local f = fs[i]
				local P = S.ground(G.pos(t))
				local from = f.lo.Position
				local goal = P + UP * 4.2
				S.warn(P, 3, 0.75, c)
				S.anim(0.45, function(a)
					f.pos = from:Lerp(goal, a) + UP * math.sin(a * math.pi) * 3
				end)
				G.after(0.7, function()
					if not (S.alive(rec) and me.alive) then
						return
					end
					f.flap = false
					f.open = 1
					S.anim(0.08, function(a)
						f.open = 1 - a
					end)
					local last = i == NF
					S.show("label", goal + UP * 1.5, { tx = last and "ARCHIVIATO!" or "GNAP!", c = cF, size = last and 1.2 or 0.8 })
					S.hit(me, P, 3, (last and 6 or 4) * k, { knock = last and 14 or 3, stun = last and 0.6 or nil, fx = item.fx, bag = rec })
					S.anim(0.4, function(a)
						f.pos = goal - UP * 3 * a
					end, function()
						S.fade(f.lo, 0.3)
						S.fade(f.hi, 0.3)
					end)
				end, "cartellina chiude")
			end, "cartellina vola")
		end
		G.after(2.3, function()
			S.say(model, "BACKUP COMPLETO", c, 0.8)
			S.anim(0.25, function(a)
				st.slide = 1 - a
			end, function()
				S.fade(drawer, 0.25)
				S.fade(handle, 0.25)
			end)
		end, "cassetto chiude")
		return true
	end

	return {
		onUnit = function(u, rec)
			if rec.units[1] ~= u then
				return
			end
			u.special = {
				every = 7,
				range = 34,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return archive(me, t, rec)
				end,
			}
		end,
	}
end
