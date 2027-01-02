-- MINIBOSS (stella E, evocazione): un mostriciattolo con la corona storta e una barra della vita
-- sopra la testa entra urlando "MINI BOSS!". Ogni tanto fa tre balzi schiaccianti di fila sul nemico:
-- prima di ogni balzo la sua ombra si allarga per terra (l'avviso), poi ricade "STOMP!". Piu' perde
-- vita (la barra si accorcia e diventa rossa) piu' diventa piccolo e veloce: "NON E' FINITA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 205, 60)
	local GREEN = Color3.fromRGB(90, 230, 90)
	local RED = Color3.fromRGB(240, 50, 40)

	local function stomps(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(180, 90, 40))
		S.hold(me, 3.4)
		S.say(me.model, "MINI BOSS!", GOLD, 0.9)
		S.pose(me.model, "ArmL", CFrame.Angles(-2.6, 0, 0), 0.25)
		S.pose(me.model, "ArmR", CFrame.Angles(-2.6, 0, 0), 0.25)
		local r = 4 + (me.radius or 1.5)
		local function hop(i)
			if i > 3 or not (me.alive and S.alive(rec)) then
				S.pose(me.model, "ArmL", CFrame.new(), 0.3)
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				return
			end
			local from = me.pos
			local to = t.alive and S.ground(G.pos(t)) or S.ground(from + (me.facing or Vector3.new(0, 0, -1)) * 6)
			S.warn(to, r, 0.65, c)
			S.anim(0.65, function(a)
				if not me.alive then
					return
				end
				me.pos = S.ground(from:Lerp(to, a))
				me.hover = math.sin(a * math.pi) * 7
				me.facing = G.flatDir(from, to)
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				me.hover = 0
				S.fx("quake", { pos = to, r = r + 2 })
				S.show("label", to + UP * 6, { tx = "STOMP!", c = GOLD, size = 0.6 + i * 0.2 })
				S.hit(me, to, r, (4 + i * 2) * k, { knock = 25 + i * 10, up = 10 + i * 5, fx = item.fx, bag = rec })
				G.after(0.15, function()
					hop(i + 1)
				end, "balzo")
			end)
		end
		G.after(0.2, function()
			hop(1)
		end, "balzi")
		return true
	end

	-- corona storta e barra della vita che seguono la testa; piu' ferito = piu' piccolo e veloce
	local function crown(me, rec)
		local model = me.model
		local cr = S.prop("crown", "crown", { GOLD }, 1)
		local back = S.part({ size = Vector3.new(4, 0.5, 0.2), color = Color3.fromRGB(30, 30, 30) })
		local bar = S.part({ size = Vector3.new(3.8, 0.35, 0.25), color = GREEN, neon = true })
		local base = 1
		pcall(function()
			base = model:GetScale()
		end)
		local speed0 = me.speed or 18
		local lastF = 1
		S.loop(function()
			if not (me.alive and model.Parent and S.alive(rec)) then
				S.remove(cr)
				S.remove(back)
				S.remove(bar)
				return false
			end
			local hp, mx = G.getHp(me)
			local f = math.clamp(hp / math.max(1, mx), 0, 1)
			if lastF - f >= 0.1 then
				lastF = f
				local sc = 0.6 + 0.4 * f
				pcall(function()
					model:ScaleTo(base * sc)
				end)
				local sp = speed0 * (1 + (1 - f) * 0.9)
				if me.heldBy then
					me.heldBy.speed = sp
				else
					me.speed = sp
				end
				S.say(model, (f < 0.5) and "NON E' FINITA!" or "AHIA!", RED, 0.8)
			end
			local top = me.pos + UP * ((me.hover or 0) + (me.height or 5) * (0.6 + 0.4 * lastF) + 0.6)
			local look = S.face(top, me.facing or Vector3.new(0, 0, -1))
			S.place(cr, look * CFrame.Angles(0, 0, 0.35) * CFrame.new(0.4, 0, 0))
			back.CFrame = look * CFrame.new(0, 2.2, 0)
			bar.Size = Vector3.new(math.max(0.1, 3.8 * f), 0.35, 0.25)
			bar.CFrame = look * CFrame.new(-1.9 + 1.9 * f, 2.2, 0)
			bar.Color = (f < 0.35) and RED or GREEN
			return true
		end, 30)
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.say(me.model, "MINI BOSS!", GOLD, 1.2)
					S.show("label", me, { tx = "MINI BOSS!", c = GOLD, size = 1.2 })
					crown(me, rec)
				end
			end
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					return stomps(me, t, rec)
				end,
			}
		end,
	}
end
