-- DIAVOLETTO (stella H, summon): i quattro diavoletti pungono col forcone come sempre, ma ogni tanto fanno
-- una partita di pallavolo con una palla di fuoco: "BAGHER!", la palla passa al compagno, "ALZATA!", vola
-- alta sopra il terzo... intanto sotto il nemico si accende il cerchio. "SCHIACCIATA!": il diavoletto la
-- tira giu' col forcone e la palla, gonfia a ogni passaggio, scoppia in fiamme. "PUNTO!", coriandoli rossi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FIRE = Color3.fromRGB(255, 120, 30)
	local RED = Color3.fromRGB(220, 30, 30)

	local function players(rec, me)
		local out = { me }
		for i = 1, #rec.units do
			local b = rec.units[i]
			if b ~= me and b.alive and b.model and b.model.Parent and #out < 3 then
				out[#out + 1] = b
			end
		end
		while #out < 3 do
			out[#out + 1] = out[#out - 1] or me
		end
		return out
	end

	local function volley(me, t, rec)
		if (rec.volleyAt or 0) > G.now() or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.volleyAt = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, FIRE)
		local team = players(rec, me)
		for i = 1, 3 do
			S.hold(team[i], 1.8)
		end
		local R = 4.5 * math.clamp(item.size or 1, 0.8, 1.5)
		local function top(b)
			return b.pos + UP * (S.height(b.model) + 1.5)
		end
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, life = 2.2, cf = CFrame.new(top(team[1])) })
		local function pass(i, from, to, time, arc, word, size)
			local b = team[i]
			if b.model and b.model.Parent then
				S.say(b.model, word, c, 0.5)
				S.pose(b.model, "ArmR", CFrame.Angles(math.rad(-140), 0, 0), 0.1)
				G.after(0.2, function()
					if b.model and b.model.Parent then
						S.pose(b.model, "ArmR", CFrame.new(), 0.15)
					end
				end, "diavoletto")
			end
			if ball.Parent then
				ball.Size = Vector3.new(size, size, size)
				S.fly(ball, from, to, time, arc)
			end
		end
		pass(1, top(team[1]), top(team[2]), 0.45, 4, "BAGHER!", 1.4)
		local P
		G.after(0.45, function()
			if not (S.alive(rec) and t.alive and ball.Parent) then
				S.remove(ball)
				return
			end
			P = S.ground(G.pos(t))
			S.warn(P, R, 1, c)
			pass(2, ball.Position, top(team[3]) + UP * 5, 0.5, 6, "ALZATA!", 1.9)
		end, "diavoletto")
		G.after(0.95, function()
			if not (P and S.alive(rec) and ball.Parent) then
				S.remove(ball)
				return
			end
			pass(3, ball.Position, P + UP * 0.8, 0.5, 0, "SCHIACCIATA!", 2.6)
		end, "diavoletto")
		G.after(1.47, function()
			S.remove(ball)
			if not (P and S.alive(rec)) then
				return
			end
			local src = (team[3].alive and team[3]) or me
			if not src.alive then
				return
			end
			S.fx("boom", { c = c, pos = P, r = R })
			S.show("label", P + UP * 5, { tx = "PUNTO!", c = RED, size = 1.2 })
			S.show("confetti", P + UP * 3, { c = RED, c2 = Color3.fromRGB(30, 30, 30), n = 18 })
			S.hit(src, P, R, 12 * k, { knock = 30, up = 15, burn = 2, fx = item.fx, bag = rec })
		end, "diavoletto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 2,
				range = 30,
				pause = 1,
				next = G.now() + 0.4,
				fn = function(me, t)
					return volley(me, t, rec)
				end,
			}
		end,
	}
end
