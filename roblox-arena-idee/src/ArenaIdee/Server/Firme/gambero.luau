-- GAMBERO (stella G, evocazione): lo sciame di gamberetti attacca come sempre. Ogni tanto uno grida
-- "INDIETRO TUTTA!": tutti si mettono in fila dando le spalle al nemico e a terra si accende la corsia
-- (l'avviso). Poi un colpo di coda e partono a ritroso uno dietro l'altro, come un trenino di siluri rosa
-- che travolge chi sta nella corsia. In fondo si girano tutti insieme e fanno "CLIC CLIC!" con le chele.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 130, 110)

	local function reverse(me0, t, rec)
		local b1 = rec.units[1]
		G.report("GDBG fn", tostring(#rec.units) .. " " .. tostring(b1 and b1.alive) .. " " .. tostring(b1 and b1.model) .. " " .. tostring(me0.model and me0.model.Parent) .. " " .. tostring(me0 == b1))
		if not (S.alive(rec) and t and t.alive) then
			return false
		end
		if rec.shrimpUntil and G.now() < rec.shrimpUntil then
			return false
		end
		local list = {}
		for _, b in ipairs(rec.units) do
			if b.alive and b.model and b.model.Parent and #list < 6 then
				list[#list + 1] = b
			end
		end
		if #list == 0 then
			return false
		end
		rec.shrimpUntil = G.now() + 7
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local head = me0.pos or G.pos(me0)
		local dir = G.flatDir(head, G.pos(t))
		local starts = {}
		for i = 1, #list do
			S.hold(list[i], 2.4)
			starts[i] = list[i].pos or G.pos(list[i])
		end
		S.say(me0.model, "INDIETRO TUTTA!", c, 1)
		-- 1) in fila, di spalle al nemico
		S.anim(0.5, function(a)
			for i = 1, #list do
				local b = list[i]
				if b.alive then
					local goal = head - dir * (i - 1) * 1.7
					b.pos = S.ground(starts[i]:Lerp(goal, S.ease.out(a)))
					b.facing = -dir
				end
			end
		end)
		local P, from, to, Q
		S.seq({
			{ 0.5, function()
				if not (t.alive and S.alive(rec)) then
					return
				end
				-- la mira si blocca qui: la corsia resta ferma fino alla partenza
				P = S.ground(G.pos(t))
				from = S.ground(head)
				to = P + dir * 4
				local L = (to - from).Magnitude
				for j = 1, 4 do
					S.warn(S.ground(from:Lerp(to, j / 4)), 2.5, 0.75, c)
				end
				for i = 1, #list do
					if list[i].model then
						S.pose(list[i].model, "Tail", CFrame.Angles(math.rad(-50), 0, 0), 0.4)
					end
				end
				S.show("label", from + UP * 4, { tx = "3... 2... CODA!", c = c, size = 0.7 })
				if L < 1 then
					to = from + dir * 6
				end
			end },
			-- 2) a ritroso con il colpo di coda: ognuno ha la sua scia (danno piccolo a gamberetto)
			{ 1.25, function()
				if not P then
					return
				end
				-- il punto delle chele si riprende qui sul nemico (avviso fermo 0,7 s)
				Q = (t.alive and S.ground(G.pos(t))) or P
				S.warn(Q, 5, 0.7, c)
				for i = 1, #list do
					local b = list[i]
					G.after((i - 1) * 0.07, function()
						if not (b.alive and S.alive(rec)) then
							return
						end
						if b.model then
							S.pose(b.model, "Tail", CFrame.new(), 0.1)
						end
						local p0 = b.pos or from
						local goal = to - dir * (i - 1) * 0.9
						local prev = p0
						local seen = {}
						S.anim(0.35, function(a)
							if not b.alive then
								return
							end
							local p = S.ground(p0:Lerp(goal, a))
							b.pos = p
							b.facing = -dir
							S.sweep(b, prev, p, 1.6, 2.5 * k, { knock = 4, fx = item.fx, bag = rec }, seen)
							prev = p
						end)
					end, "gambero coda")
				end
			end },
			-- 3) si girano e chiudono le chele sul punto d'arrivo
			{ 1.95, function()
				if not (Q and S.alive(rec)) then
					return
				end
				for i = 1, #list do
					if list[i].alive and list[i].facing then
						list[i].facing = -list[i].facing
					end
				end
				S.show("label", Q + UP * 4, { tx = "CLIC CLIC!", c = c, size = 1.1 })
				S.fx("pop", { c = c, pos = Q, r = 5 })
				S.hit(me0.alive and me0 or list[1], Q, 5, 6 * k, { knock = 18, stun = 0.4, fx = item.fx, bag = rec })
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 28,
				pause = 2.4,
				fn = function(me, t)
					return reverse(me, t, rec)
				end,
			}
		end,
	}
end
