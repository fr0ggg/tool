-- CARGO SPAZIALE (stella L, mount): il camion dello spazio carica lento e pesante come sempre. Ogni tanto
-- si ferma e fa una CONSEGNA ESPRESSA: un laser rosso a codice a barre passa avanti e indietro sul nemico
-- ("BIP! DESTINATARIO TROVATO!"), il portellone si apre e una cassa gigante vola giu' e gli si chiude
-- addosso: e' impacchettato! La cassa trema ("FRAGILE!") e poi scoppia tra palline di polistirolo che lo
-- sparano in aria: "CONSEGNATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(190, 140, 80)
	local TAPE = Color3.fromRGB(240, 200, 60)
	local RED = Color3.fromRGB(255, 40, 40)
	local FOAM = Color3.fromRGB(250, 250, 245)

	local function deliver(me, t, rec)
		local model = me.model
		if rec.cargoBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local cHull = item.colors[2] or TAPE
		rec.cargoBusy = true
		S.hold(me, 2.8)
		local T = S.ground(G.pos(t))
		me.facing = G.flatDir(me.pos, T)
		local h = math.clamp(me.height or 6, 4, 14)
		S.say(model, "BIP! DESTINATARIO TROVATO!", cHull, 0.9)
		S.warn(T, 4, 1.0, c)
		-- il laser a codice a barre che spazza avanti e indietro
		local scan = S.part({ size = Vector3.new(7, 0.15, 0.25), color = c, neon = true, transp = 0.2, life = 0.95, shadow = false })
		local fwd = me.facing
		S.anim(0.9, function(a)
			if scan.Parent then
				scan.CFrame = S.face(T + UP * 0.2 + fwd * math.sin(a * math.pi * 4) * 3, fwd)
			end
		end)
		-- il portellone sotto la pancia
		local ok, hatch = pcall(S.lid, model, { size = Vector3.new(h * 0.4, 0.3, h * 0.4), pos = Vector3.new(0, 0.3, 0), color = cHull, deg = 100 })
		if ok and hatch then
			hatch:open(0.3, 100)
			S.remove(hatch.part, 2.9)
		end
		local crate = S.part({ size = Vector3.new(5, 5, 5), color = WOOD, mat = "WoodPlanks", life = 2.6 })
		local tape = S.part({ size = Vector3.new(5.1, 0.8, 5.1), color = TAPE, mat = "Fabric", life = 2.6 })
		local st = { p = me.pos + UP * h, wob = 0 }
		S.loop(function(dt, tt)
			if not crate.Parent then
				return false
			end
			local cf = CFrame.new(st.p) * CFrame.Angles(math.sin(tt * 45) * st.wob, 0, math.cos(tt * 41) * st.wob)
			crate.CFrame = cf
			if tape.Parent then
				tape.CFrame = cf
			end
			return true
		end, 2.6)
		local p0 = st.p
		S.anim(0.6, function(a)
			st.p = p0:Lerp(T + UP * 13, a) + UP * (6 * 4 * a * (1 - a))
		end, function()
			S.anim(0.35, function(a)
				st.p = (T + UP * 13):Lerp(T + UP * 2.5, a * a)
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("thud", { pos = T, r = 4 })
				S.shake(T, 0.5)
				S.show("label", T + UP * 6, { tx = "IMPACCHETTATO!", c = cHull, size = 1 })
				S.hit(me, T, 3.6, 8 * k, { knock = 2, stun = 1.1, fx = item.fx, bag = rec })
				st.wob = 0.06
				S.warn(T, 4.5, 0.85, c)
				S.say(crate, "FRAGILE!", RED, 0.8)
			end)
		end)
		S.seq({
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.remove(crate)
				S.remove(tape)
				S.show("props", T + UP * 2.5, { mode = "ball", c = FOAM, n = 12, size = 0.5 })
				S.show("props", T + UP * 2.5, { mode = "cube", c = WOOD, n = 6, size = 0.7 })
				S.show("label", T + UP * 7, { tx = "CONSEGNATO!", c = TAPE, size = 1.3 })
				S.fx("pop", { c = FOAM, pos = T + UP * 2, r = 4 })
				S.hit(me, T, 4.5, 6 * k, { knock = 16, up = 30, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				if hatch and me.alive then
					hatch:close(0.3)
				end
				if model.Parent then
					S.say(model, "FIRMA QUI!", cHull, 0.7)
				end
			end },
			{ 2.8, function()
				rec.cargoBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 24, pause = 2.6, next = G.now() + 0.5, fn = function(me, t)
				return deliver(me, t, rec)
			end }
		end,
	}
end
