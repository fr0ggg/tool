-- LUPO (stella B): un lupo alza il muso e ulula "AUUUU!": arrivano due lupi spettrali azzurri.
-- Tutti insieme girano in tondo attorno al nemico stringendo il cerchio (chi e' dentro rallenta);
-- quando il cerchio e' stretto compare il segno rosso al centro e il branco si lancia tutto insieme.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GHOST = Color3.fromRGB(120, 200, 255)
	local RED = Color3.fromRGB(255, 80, 70)

	-- lupo spettrale fatto di pezzi luminosi
	local function spirit()
		local w = {
			body = S.part({ size = Vector3.new(1.2, 1.1, 2.6), color = GHOST, neon = true, transp = 0.4, life = 4 }),
			head = S.part({ size = Vector3.new(0.9, 0.9, 1.1), color = GHOST, neon = true, transp = 0.35, life = 4 }),
			tail = S.part({ size = Vector3.new(0.3, 0.3, 1.3), color = GHOST, neon = true, transp = 0.5, life = 4 }),
		}
		return w
	end
	local function placeSpirit(w, p, look, t)
		if not w.body.Parent then
			return
		end
		local bob = math.abs(math.sin(t * 14)) * 0.4
		local cf = S.face(p + UP * (1.2 + bob), look)
		w.body.CFrame = cf
		w.head.CFrame = cf * CFrame.new(0, 0.5, -1.6)
		w.tail.CFrame = cf * CFrame.new(0, 0.4, 1.7) * CFrame.Angles(math.rad(25), math.sin(t * 20) * 0.4, 0)
	end
	local function removeSpirit(w)
		if w.body.Parent then
			S.fx("poof", { pos = w.body.Position, r = 2, c = GHOST })
		end
		S.remove(w.body)
		S.remove(w.head)
		S.remove(w.tail)
	end

	local function hunt(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		if rec.huntUntil and G.now() < rec.huntUntil then
			return false
		end
		rec.huntUntil = G.now() + 9
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GHOST)
		local pack = {}
		for _, w in ipairs(rec.units) do
			if w.alive and w.model and w.model.Parent and (w.pos - me.pos).Magnitude < 30 then
				pack[#pack + 1] = w
				S.hold(w, 3.7)
			end
		end

		-- 1) ululato
		S.pose(model, "Head", CFrame.Angles(math.rad(-40), 0, 0), 0.25)
		S.say(model, "AUUUUUU!", GHOST, 1.2)
		S.fx("pulse", { pos = me.pos + UP * 2, r = 6, c = c })
		local spirits = {}
		local C = G.pos(t)
		S.seq({
			{ 0.4, function()
				if not (S.alive(rec) and t.alive) then
					return
				end
				S.pose(model, "Head", CFrame.new(), 0.2)
				for i = 1, 2 do
					spirits[i] = spirit()
					S.fx("spawn", { pos = S.ground(me.pos + Vector3.new(i * 2 - 3, 0, 0) * 2), r = 2, c = GHOST })
				end
				C = G.pos(t)
				S.warn(S.ground(C), 11, 2.2, c)
				-- 2) girotondo che si stringe
				local slowAt = 0
				local starts = {}
				for i = 1, #pack do
					starts[i] = pack[i].pos
				end
				S.anim(2.2, function(a, dt)
					if t.alive then
						C = G.pos(t)
					end
					local R = 11 - 7 * a
					local spin = a * math.pi * 3
					local n = #spirits + #pack
					local idx = 0
					for i = 1, #spirits do
						idx = idx + 1
						local ang = spin + idx / n * math.pi * 2
						local p = S.ground(C + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
						placeSpirit(spirits[i], p, Vector3.new(-math.sin(ang), 0, math.cos(ang)), a * 2.2 + i)
					end
					for i = 1, #pack do
						idx = idx + 1
						local w = pack[i]
						if w.alive then
							local ang = spin + idx / n * math.pi * 2
							local goal = S.ground(C + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R)
							w.pos = S.ground(starts[i]:Lerp(goal, math.min(1, a * 4)))
							w.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
						end
					end
					slowAt = slowAt - dt
					if slowAt <= 0 then
						slowAt = 0.5
						local list = G.targets(me.team, C, R)
						for j = 1, #list do
							S.status(list[j].u, "slow", 0.6, 0.5, me)
						end
					end
				end)
			end },
			-- 3) segno rosso al centro
			{ 2.6, function()
				if S.alive(rec) then
					C = S.ground(C)
					S.warn(C, 4, 0.6, RED)
					S.say(model, "GRRR!", RED, 0.6)
				end
			end },
			-- 4) tutti insieme al centro
			{ 3.2, function()
				if not S.alive(rec) then
					for i = 1, #spirits do
						removeSpirit(spirits[i])
					end
					return
				end
				local froms = {}
				for i = 1, #spirits do
					froms[i] = spirits[i].body.Parent and spirits[i].body.Position or C
				end
				local pfrom = {}
				for i = 1, #pack do
					pfrom[i] = pack[i].pos
				end
				S.anim(0.2, function(a)
					for i = 1, #spirits do
						placeSpirit(spirits[i], S.ground(froms[i]:Lerp(C, a)), G.flatDir(froms[i], C), a + i)
					end
					for i = 1, #pack do
						if pack[i].alive then
							pack[i].pos = S.ground(pfrom[i]:Lerp(C, a * 0.8))
						end
					end
				end, function()
					for i = 1, #spirits do
						removeSpirit(spirits[i])
					end
					S.fx("nova", { pos = C, r = 5, c = c })
					S.hit(me, C, 4.5, 10 * k, { knock = 50, fx = item.fx, bag = rec })
					S.show("label", C + UP * 4, { tx = "BRANCO!", c = GHOST })
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 28,
				pause = 3.5,
				fn = function(me, t)
					return hunt(me, t, rec)
				end,
			}
		end,
	}
end
