-- ARCIERE (stella E): i due arcieri tirano le loro frecce normali. Ogni tanto lavorano in coppia:
-- tendono l'arco e sulla punta della freccia si accende una lucina. Il primo tira una freccia a
-- VENTOSA ("FLOP!"): si attacca ai piedi del nemico e lo incolla a terra. Il secondo, appena dopo,
-- tira in alto una freccia con la RETE: un quadrato di corde cala sul nemico incollato e lo impiglia
-- ("IMPIGLIATO!"). Se uno dei due e' solo, fa tutte e due le frecce di fila.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(150, 105, 60)
	local CUP = Color3.fromRGB(230, 60, 60)
	local ROPE = Color3.fromRGB(215, 190, 130)
	local GLOW = Color3.fromRGB(255, 245, 160)

	local function arrow(from, to, time, arc, tipColor, done)
		local shaft = S.part({ size = Vector3.new(0.15, 0.15, 2.2), color = WOOD, life = time + 0.3 })
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = tipColor, life = time + 0.3 })
		local last = from
		S.anim(time, function(a)
			local p = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
			local dd = p - last
			if dd.Magnitude > 0.01 then
				local cf = CFrame.lookAt(p, p + dd)
				shaft.CFrame = cf
				tip.CFrame = cf * CFrame.new(0, 0, -1.2)
			end
			last = p
		end, function()
			S.remove(shaft)
			S.remove(tip)
			done()
		end)
	end

	-- tende l'arco: braccia in posa e lucina sulla punta (0,6 s), poi tira
	local function draw(me, model, c)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-90), 0, 0), 0.2)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-90), 0, math.rad(-30)), 0.2)
		local glow = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = c, neon = true, life = 0.7 })
		S.anim(0.6, function(a)
			if glow.Parent and me.alive then
				glow.CFrame = CFrame.new(G.pos(me) + UP * 1.5 + (me.facing or Vector3.new(0, 0, -1)) * 1.8)
				glow.Size = Vector3.new(1, 1, 1) * (0.4 + a * 0.6)
			end
		end)
	end

	local function rest(model)
		G.after(0.5, function()
			if model.Parent then
				S.pose(model, "ArmL", CFrame.new(), 0.3)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
			end
		end, "arciere riposo")
	end

	local function cup(me, target, rec, k, done)
		local model = me.model
		local p = S.ground(G.pos(target))
		draw(me, model, GLOW)
		S.warn(p, 2.8, 0.6, CUP)
		S.say(model, "PRONTI...", GLOW, 0.6)
		G.after(0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			arrow(G.pos(me) + UP * 1.5, p + UP * 0.6, 0.3, 2, CUP, function()
				local _, list = S.hit(me, p, 2.8, 5 * k, { knock = 0, fx = rec.item.fx, bag = rec })
				S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.4, 1.4), cf = CFrame.new(p + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), color = CUP, life = 2.2 })
				S.show("label", p + UP * 3, { tx = "FLOP!", c = CUP })
				for i = 1, #list do
					S.status(list[i].u, "glue", 1.8, 1, me)
				end
				if done then
					done(p)
				end
			end)
			rest(model)
		end, "arciere ventosa")
	end

	local function net(me, p, rec, k)
		local model = me.model
		if not (model and model.Parent and me.alive and S.alive(rec)) then
			return
		end
		draw(me, model, ROPE)
		S.warn(p, 4, 0.7, ROPE)
		S.say(model, "RETE!", ROPE, 0.7)
		G.after(0.7, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			arrow(G.pos(me) + UP * 1.5, p + UP * 8, 0.35, 4, ROPE, function()
				-- la rete: un quadrato di corde che cala e si stringe
				local ropes = {}
				for i = 1, 6 do
					local horiz = i <= 3
					ropes[i] = S.part({ size = horiz and Vector3.new(7, 0.15, 0.15) or Vector3.new(0.15, 0.15, 7), color = ROPE, mat = "Fabric", life = 2.8 })
				end
				S.anim(0.4, function(a)
					local y = 8 - 7 * a
					local s = 1 - a * 0.35
					for i = 1, 6 do
						local off = ((i - 1) % 3 - 1) * 2.4 * s
						local o = i <= 3 and Vector3.new(0, 0, off) or Vector3.new(off, 0, 0)
						ropes[i].CFrame = CFrame.new(p + UP * y + o)
						ropes[i].Size = i <= 3 and Vector3.new(7 * s, 0.15, 0.15) or Vector3.new(0.15, 0.15, 7 * s)
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					local _, list = S.hit(me, p, 4, 8 * k, { knock = 0, stun = 1.2, fx = rec.item.fx, bag = rec })
					if #list > 0 then
						S.show("label", p + UP * 4, { tx = "IMPIGLIATO!", c = ROPE })
						S.status(list[1].u, "slow", 2.5, 1, me)
					end
					G.after(1.8, function()
						for i = 1, 6 do
							if ropes[i].Parent then
								S.fade(ropes[i], 0.5)
							end
						end
					end, "arciere rete via")
				end)
			end)
			rest(model)
		end, "arciere rete")
	end

	return {
		onUnit = function(u, rec)
			rec.archers = (rec.archers or 0) + 1
			local role = rec.archers % 2 -- 1: ventosa, 0: rete
			u.special = {
				every = 7,
				range = 30,
				pause = 2,
				fn = function(me, target)
					if not (me.model and target and target.alive and S.alive(rec)) then
						return false
					end
					local k = S.mul(rec.item)
					S.hold(me, role == 1 and 1.8 or 2.4)
					rec.lastCup = rec.lastCup or 0
					if role == 1 then
						rec.lastCup = G.now()
						rec.cupAt = nil
						-- se il compagno non c'e' piu', tira anche la rete
						local mate = false
						for i = 1, #rec.units do
							if rec.units[i] ~= me and rec.units[i].alive then
								mate = true
							end
						end
						cup(me, target, rec, k, function(p)
							rec.cupAt = p
							if not mate then
								G.after(0.3, function()
									net(me, p, rec, k)
								end, "arciere solo")
							end
						end)
					else
						-- la rete arriva dopo la ventosa del compagno (o sul nemico, se non c'e')
						G.after(0.95, function()
							local p = rec.cupAt
							if not p or G.now() - rec.lastCup > 3 then
								p = target.alive and S.ground(G.pos(target)) or nil
							end
							if p then
								net(me, p, rec, k)
							end
						end, "arciere aspetta")
					end
					return true
				end,
			}
		end,
	}
end
