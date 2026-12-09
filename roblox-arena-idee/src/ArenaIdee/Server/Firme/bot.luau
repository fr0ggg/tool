-- BOT (stella E, evocazione): i due omini squadrati [BOT] sparano come sempre. Ogni tanto pero' si
-- piantano, scrivono "MIRA: 100%" e tendono un mirino rosso fino al nemico (la linea e' l'avviso):
-- tre puntini perfetti filano lungo quella linea, uno dopo l'altro. Subito dopo il bot "calcola il
-- percorso ottimale" e parte di corsa in linea retta, troppo dritto: sbatte contro un muro che non
-- c'e', "ERRORE", sfarfalla di quadratini con la testa storta e resta piantato un attimo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 50, 60)
	local CYAN = Color3.fromRGB(80, 220, 255)

	-- corsa troppo dritta e testata contro il nulla (solo scena, niente danni)
	local function crash(me, dir)
		local model = me.model
		if not (me.alive and model and model.Parent) then
			return
		end
		local from = me.pos
		local to = S.ground(from + dir * 9)
		S.say(model, "PERCORSO OTTIMALE", CYAN, 0.6)
		S.anim(0.45, function(a)
			if me.alive then
				me.pos = S.ground(from:Lerp(to, a))
				me.facing = dir
			end
		end, function()
			if not (me.alive and model.Parent) then
				return
			end
			S.fx("thud", { pos = me.pos + dir * 1.5, r = 2 })
			S.show("label", me.pos + UP * 5, { tx = "ERRORE", c = RED })
			S.show("glitch", model, { c = RED, dur = 1.1 })
			S.show("sparkle", model, { c = CYAN, n = 8 })
			S.pose(model, "Head", CFrame.Angles(0, 0, math.rad(28)), 0.12)
			S.seq({ { 1.1, function()
				if model.Parent then
					S.pose(model, "Head", CFrame.new(), 0.2)
				end
			end } })
		end)
	end

	local function precise(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local k = S.mul(rec.item)
		local c = G.fxColor(rec.item.fx, RED)
		local from = me.pos + UP * ((me.height or 4) * 0.6)
		local aimV = G.pos(t) - from
		if aimV.Magnitude < 2 then
			return false
		end
		local dir = G.flatDir(me.pos, G.pos(t))
		local len = math.min(42, aimV.Magnitude + 8)
		local to = from + aimV.Unit * len
		S.hold(me, 2.4)
		me.facing = dir
		S.show("label", from + UP * 3, { tx = "MIRA: 100%", c = CYAN, size = 0.7 })
		-- il mirino: una riga rossa sottile fissa per 0,7 s
		local sight = S.part({ size = Vector3.new(0.12, 0.12, len), cf = CFrame.lookAt((from + to) / 2, to), color = c, neon = true, transp = 0.35, life = 0.75 })
		S.anim(0.7, function(a)
			if sight.Parent then
				sight.Transparency = 0.6 - 0.4 * math.abs(math.sin(a * 18))
			end
		end)
		for i = 1, 3 do
			S.seq({ { 0.7 + (i - 1) * 0.16, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local dot = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), pos = from, color = c, neon = true, life = 0.3 })
				S.fly(dot, from, to, 0.18, 0, function()
					S.remove(dot)
				end)
				S.fx("muzzle", { c = c, pos = from })
				S.line(me, from, to, 1.1, 4 * k, { knock = 12, fx = rec.item.fx, bag = rec })
			end } })
		end
		S.seq({ { 1.35, function()
			crash(me, dir)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 38,
				pause = 2.4,
				fn = function(me, t)
					return precise(me, t, rec)
				end,
			}
		end,
	}
end
