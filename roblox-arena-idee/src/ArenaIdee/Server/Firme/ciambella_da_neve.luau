-- CIAMBELLA DA NEVE (stella P, mount): giri su te stesso giu' per la discesa lasciando la scia gelata, come
-- sempre. Ogni tanto pero' la ciambella frena e si aggancia dietro tre ciambelle amiche con le corde:
-- "TRENINO!". Comincia a girare come una trottola e le altre le volano attorno in fila, sempre piu' larghe
-- (l'anello a terra e' l'avviso): la frusta di ciambelle spazza chi c'e' intorno, "WHEEE!". Poi l'ultima
-- si sgancia, vola ad arco e piomba sul nemico (cerchio azzurro): "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOLE = Color3.fromRGB(30, 40, 60)
	local ROPE = Color3.fromRGB(240, 200, 80)
	local N = 3

	local function whip(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or Color3.fromRGB(110, 190, 255)
		local cB = item.colors[2] or Color3.fromRGB(40, 90, 200)
		local c = G.fxColor(item.fx, Color3.fromRGB(170, 230, 255))
		S.hold(me, 2.8)
		local C = S.ground(me.pos)
		local L = 3
		local tubes = {}
		for i = 1, N do
			tubes[i] = {
				ring = S.part({ shape = "Cylinder", size = Vector3.new(1.1, 3.4, 3.4), color = (i % 2 == 1) and cA or cB, life = L }),
				hole = S.part({ shape = "Cylinder", size = Vector3.new(1.15, 1.3, 1.3), color = HOLE, life = L }),
				rope = S.part({ size = Vector3.new(0.2, 0.2, 1), color = ROPE, life = L }),
				free = false,
				pos = C,
			}
		end
		local st = { ang = 0, spd = 1, gap = 0.5 }
		S.loop(function(dt)
			if not tubes[1].ring.Parent then
				return false
			end
			st.ang = st.ang + st.spd * dt
			local prev = C + UP * 1
			for i = 1, N do
				local tb = tubes[i]
				if not tb.free then
					local r = i * 3.4 * st.gap + 1.5
					tb.pos = C + UP * 1 + Vector3.new(math.cos(st.ang - i * 0.25), 0, math.sin(st.ang - i * 0.25)) * r
				end
				local flat = CFrame.new(tb.pos) * CFrame.Angles(0, 0, math.pi / 2)
				tb.ring.CFrame = flat
				tb.hole.CFrame = flat
				if not tb.free then
					local len = (tb.pos - prev).Magnitude
					if len > 0.1 then
						tb.rope.Size = Vector3.new(0.2, 0.2, len)
						tb.rope.CFrame = CFrame.lookAt((tb.pos + prev) / 2, tb.pos)
					end
					prev = tb.pos
				else
					tb.rope.Transparency = 1
				end
			end
			return S.alive(rec)
		end, L)
		S.say(model, "TRENINO!", cA, 0.6)
		S.anim(0.4, function(a)
			st.gap = 0.5 + 0.5 * S.ease.back(a)
		end)
		S.warn(C, N * 3.4 + 2.5, 0.8, c)
		S.anim(0.8, function(a)
			st.spd = 1 + 9 * a
		end)
		local seen = {}
		S.seq({
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "WHEEE!", cB, 0.6)
				S.show("ring", C, { c = c, r = N * 3.4 + 2, n = 2 })
				local tb = tubes[N]
				local last = tb.pos
				S.anim(0.6, function()
					if me.alive then
						S.sweep(me, last, tubes[N].pos, 2.2, 4 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
					end
					last = tubes[N].pos
				end)
			end },
			{ 1.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local tgt = (t and t.alive) and t or S.enemy(me, 40)
				local P = S.ground(tgt and G.pos(tgt) or (C + (me.facing or Vector3.new(0, 0, -1)) * 12))
				S.warn(P, 4, 0.75, c)
				local tb = tubes[N]
				tb.free = true
				local from = tb.pos
				S.anim(0.75, function(a)
					tb.pos = from:Lerp(P + UP * 1, a) + UP * math.sin(a * math.pi) * 9
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "PLOF!", c = cA, size = 1.3 })
					S.show("props", P + UP, { mode = "ball", c = Color3.fromRGB(245, 250, 255), n = 8 })
					local _, list = S.hit(me, P, 4, 9 * k, { knock = 8, up = 6, fx = item.fx, bag = rec })
					for n = 1, #list do
						S.status(list[n].u, "slow", 1.5)
					end
				end)
				S.anim(0.6, function(a)
					st.spd = 10 * (1 - a)
				end)
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(tubes[i].ring, 0.3)
					S.fade(tubes[i].hole, 0.3)
					S.fade(tubes[i].rope, 0.3)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return whip(me, t, rec)
				end,
			}
		end,
	}
end
