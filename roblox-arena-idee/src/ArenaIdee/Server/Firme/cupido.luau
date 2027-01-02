-- CUPIDO (stella D): l'angioletto vola e tira le sue frecce normali. Ogni tanto si ferma, tende l'arco
-- ("MIRA... AMORE!") e sotto i nemici vicini (fino a due) si accendono cerchietti rosa: partono frecce
-- con la punta a cuore. Chi viene preso resta incantato (cuoricini sopra la testa) e un NASTRO ROSA lo
-- lega: se i colpiti sono due, il nastro li tira l'uno verso l'altro finche' non si scontrano ("SMACK!");
-- se e' uno solo, lo lega a un palloncino a cuore piantato per terra che alla fine scoppia ("POP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 105, 170)
	local ROSE = Color3.fromRGB(255, 190, 215)
	local WOOD = Color3.fromRGB(235, 215, 170)

	-- freccia con la punta a cuore (asta + pallina rosa), vola ad arco basso
	local function arrow(from, to, done)
		local d = to - from
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, -1, 0)
		end
		d = d.Unit
		local shaft = S.part({ size = Vector3.new(0.15, 0.15, 2), color = WOOD, life = 2 })
		local tip = S.part({ size = Vector3.new(0.6, 0.6, 0.6), shape = "Ball", color = PINK, neon = true, life = 2 })
		S.anim(0.3, function(a)
			local p = from:Lerp(to, a) + UP * (3 * a * (1 - a))
			local cf = CFrame.lookAt(p, p + d)
			shaft.CFrame = cf
			tip.CFrame = cf * CFrame.new(0, 0, -1.1)
		end, function()
			S.remove(shaft)
			S.remove(tip)
			done()
		end)
	end

	local function love(me, target, rec)
		local model = me.model
		if not (model and model.Parent and target and target.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		S.hold(me, 3.2)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(-80), 0, math.rad(10)), 0.25)
		S.pose(model, "ArmR", CFrame.Angles(math.rad(-80), 0, math.rad(-25)), 0.25)
		S.say(model, "MIRA... AMORE!", c, 0.8)
		-- fino a due bersagli, con la mira bloccata ora (avviso 0,7 s)
		local spots = {}
		for _, e in ipairs(S.targets(me.team, G.pos(target), 16)) do
			if #spots < 2 then
				local p = S.ground(G.pos(e.u))
				spots[#spots + 1] = p
				S.warn(p, 2.6, 0.7, c)
			end
		end
		local lovers = {}
		S.seq({
			{ 0.7, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "ArmR", CFrame.Angles(math.rad(-80), 0, math.rad(15)), 0.08)
				for i = 1, #spots do
					local p = spots[i]
					arrow(G.pos(me) + UP * 1.5, p + UP * 2, function()
						local _, list = S.hit(me, p, 2.6, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for j = 1, #list do
							local o = list[j].u
							if #lovers < 2 and o ~= lovers[1] then
								lovers[#lovers + 1] = o
								S.status(o, "charm", 1.4, 1, me)
								S.show("glyphs", o, { tx = "♥", c = c, n = 5, mode = "rise" })
							end
						end
					end)
				end
			end },
			-- il nastro rosa: due innamorati si tirano, uno solo finisce legato al palloncino
			{ 1.15, function()
				if not (S.alive(rec) and lovers[1] and lovers[1].alive) then
					return
				end
				local a, b = lovers[1], lovers[2]
				local balloon, stick
				local anchor
				if not b then
					anchor = S.ground(G.pos(a) + G.flatDir(G.pos(me), G.pos(a)) * 5)
					stick = S.part({ size = Vector3.new(0.15, 4, 0.15), cf = CFrame.new(anchor + UP * 2), color = WOOD, life = 3 })
					balloon = S.part({ size = Vector3.new(2.2, 2.2, 1.2), shape = "Ball", cf = CFrame.new(anchor + UP * 4.8), color = c, neon = true, life = 3 })
					S.say(balloon, "LEGATO!", ROSE, 1.2)
				else
					S.say(G.pos(a):Lerp(G.pos(b), 0.5) + UP * 4, "INNAMORATI!", ROSE, 1.2)
				end
				local mid = b and S.ground(G.pos(a):Lerp(G.pos(b), 0.5)) or anchor
				S.warn(mid, 4, 1.4, c)
				local ribbon = S.part({ size = Vector3.new(0.25, 0.25, 1), color = ROSE, neon = true, life = 3 })
				S.anim(1.4, function()
					if not (S.alive(rec) and a.alive) then
						return
					end
					local pa = G.pos(a)
					local pb = (b and b.alive) and G.pos(b) or (anchor + UP * 3)
					local len = (pb - pa).Magnitude
					if len > 0.2 then
						ribbon.Size = Vector3.new(0.25, 0.25, len)
						ribbon.CFrame = CFrame.lookAt(pa:Lerp(pb, 0.5), pb)
					end
					local want = Vector3.new(mid.X - pa.X, 0, mid.Z - pa.Z)
					if want.Magnitude > 1.5 then
						G.pull(a, want * 0.06)
					end
					if b and b.alive then
						local pb2 = G.pos(b)
						G.pull(b, Vector3.new(mid.X - pb2.X, 0, mid.Z - pb2.Z) * 0.06)
					end
				end, function()
					S.remove(ribbon)
					if not S.alive(rec) then
						return
					end
					S.hit(me, mid, 4, 6 * k, { knock = 35, up = 25, fx = item.fx, bag = rec })
					S.fx("pop", { pos = mid + UP * 2, r = 4, c = c })
					S.show("confetti", mid + UP * 2, { c = c, c2 = ROSE, n = 14 })
					S.show("label", mid + UP * 4, { tx = b and "SMACK!" or "POP!", c = ROSE })
					S.remove(balloon)
					S.remove(stick)
				end)
			end },
			{ 2.7, function()
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
					S.pose(model, "ArmR", CFrame.new(), 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.8,
				fn = function(me, t)
					return love(me, t, rec)
				end,
			}
		end,
	}
end
