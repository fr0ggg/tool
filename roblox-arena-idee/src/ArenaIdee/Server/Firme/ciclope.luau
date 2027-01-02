-- CICLOPE (stella C): la palpebra si alza piano e si vede l'OCCHIONE che si accende. Per terra si segna
-- la riga dello sguardo (l'avviso) e parte il raggio: chi colpisce diventa di pietra per un attimo
-- ("PIETRA!"). Intanto il ciclope strappa un masso da terra, lo alza sopra la testa e lo scaglia sul
-- cerchio segnato: chi era di pietra va in pezzi ("CRASH!") e si fa molto piu' male.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EYE = Color3.fromRGB(255, 255, 240)
	local GLOW = Color3.fromRGB(255, 220, 90)
	local STONE = Color3.fromRGB(130, 130, 125)

	local function gaze(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GLOW)
		local skin = (item.colors and item.colors[1]) or Color3.fromRGB(220, 170, 130)
		S.hold(me, 3)
		local h = math.clamp(me.height or 9, 4, 25)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local eyePos = me.pos + UP * h * 0.86 + dir * ((me.radius or 2) * 0.6 + 0.4)
		local es = math.clamp(h * 0.13, 0.8, 3)
		local eye = S.part({ shape = "Ball", size = Vector3.new(es, es, es), cf = CFrame.new(eyePos), color = EYE, life = 3 })
		local iris = S.part({ shape = "Ball", size = Vector3.new(es * 0.5, es * 0.5, es * 0.5), cf = CFrame.new(eyePos + dir * es * 0.3), color = c, neon = true, life = 3 })
		local lid = S.part({ size = Vector3.new(es * 1.2, es * 0.7, es * 0.4), color = skin, life = 3 })
		S.anim(0.6, function(a)
			if lid.Parent then
				lid.CFrame = CFrame.lookAt(eyePos + dir * es * 0.45 + UP * (es * 0.6 * a), eyePos + dir * 2 + UP * (es * 0.6 * a))
			end
		end)
		S.say(model, "TI VEDO...", c, 0.8)
		local tp = S.ground(G.pos(t))
		for i = 1, 3 do
			S.warn(S.ground(me.pos:Lerp(tp, i / 3)), 2, 0.7, c)
		end
		local stone = {}
		S.seq({
			-- il raggio pietrificante
			{ 0.7, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				local goal = (t.alive and (G.pos(t) - tp).Magnitude < 8) and G.pos(t) or tp + UP * 1.5
				S.fx("line", { from = eyePos, to = goal, c = c, w = 0.5, big = true })
				S.fx("beamhit", { pos = goal, c = c })
				for _, e in ipairs(G.targets(me.team, goal, 2.5)) do
					local o = e.u
					stone[o] = true
					S.hitOne(me, o, 5 * k, { knock = 0, freeze = 1.5, fx = item.fx, bag = rec })
					S.show("tint", o, { c = STONE, dur = 1.5 })
					S.show("label", o, { tx = "PIETRA!", c = STONE })
				end
				-- il masso: si alza sopra la testa
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(-160), 0, 0), 0.3)
				S.fx("uproot", { pos = S.ground(me.pos + dir * 2), r = 2 })
			end },
			{ 1.2, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.remove(eye)
				S.remove(iris)
				S.remove(lid)
				local land = (t.alive and (G.pos(t) - tp).Magnitude < 10) and S.ground(G.pos(t)) or tp
				local rs = math.clamp(h * 0.3, 1.5, 5)
				local rock = S.part({ shape = "Ball", size = Vector3.new(rs, rs * 0.85, rs), color = STONE, mat = "Slate", life = 2 })
				local top = me.pos + UP * (h + rs * 0.5)
				rock.CFrame = CFrame.new(top)
				S.warn(land, 3.8, 0.8, STONE)
				S.say(model, "HUUURGH!", Color3.new(1, 1, 1), 0.7)
				S.seq({
					{ 0.25, function()
						S.pose(model, "ArmR", CFrame.Angles(math.rad(40), 0, 0), 0.2)
						S.pose(model, "ArmL", CFrame.Angles(math.rad(40), 0, 0), 0.2)
						S.fly(rock, top, land + UP * rs * 0.4, 0.55, 5, function()
							S.remove(rock)
							if not S.alive(rec) then
								return
							end
							S.fx("crater", { pos = land, r = 3 })
							for _, e in ipairs(G.targets(me.team, land + UP * 1.5, 3.8)) do
								local o = e.u
								if stone[o] then
									S.hitOne(me, o, 14 * k, { knock = 60, fx = item.fx, bag = rec })
									S.show("label", o, { tx = "CRASH!", c = STONE, size = 1.3 })
									S.show("props", G.pos(o), { mode = "cube", c = STONE, n = 12, size = 0.6 })
								else
									S.hitOne(me, o, 7 * k, { knock = 45, fx = item.fx, bag = rec })
								end
							end
						end, 1)
					end },
					{ 0.9, function()
						if model.Parent then
							S.pose(model, "ArmR", CFrame.new(), 0.3)
							S.pose(model, "ArmL", CFrame.new(), 0.3)
						end
					end },
				})
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return gaze(me, t, rec)
				end,
			}
		end,
	}
end
