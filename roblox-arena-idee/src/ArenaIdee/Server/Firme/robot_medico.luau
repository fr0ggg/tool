-- ROBOT MEDICO (stella L, summon): il robottino infermiere ti segue e ti rimette in sesto come sempre. Ogni
-- tanto fa "CONTROLLO!": dalla fessura sul petto stampa una striscia di CEROTTINI con la faccina. Il primo
-- vola su di te e ti cura ("CEROTTINO!"); gli altri tre li spara sul nemico uno dopo l'altro (il cerchio
-- e' l'avviso), "TAC! TAC! TAC!", e gli restano appiccicati addosso, che lo rallentano. Poi il robot
-- prende il filo, "AL TRE... STRAPPO!", e glieli toglie tutti insieme: "AHIA!", e il nemico fa un saltello.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 250)
	local RED = Color3.fromRGB(230, 60, 70)
	local SKIN = Color3.fromRGB(245, 205, 160)

	local function sticker(pos)
		local p = S.part({ size = Vector3.new(1.6, 0.7, 0.15), color = SKIN, life = 3.4, cf = CFrame.new(pos) })
		local dot = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.2), color = Color3.fromRGB(255, 220, 60), neon = true, life = 3.4, cf = CFrame.new(pos) })
		return { p = p, dot = dot }
	end

	local function care(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local P = S.ground(G.pos(target))
		S.hold(me, 2.8)
		S.say(me.model, "CONTROLLO!", c, 0.7)
		S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-90), 0, 0), 0.25)
		local chest = me.pos + UP * ((me.height or 5) * 0.6)
		S.part({ size = Vector3.new(1.8, 0.2, 0.3), color = c, neon = true, life = 2.6, cf = CFrame.new(chest + G.flatDir(me.pos, P) * 1.2) })
		-- il primo cerotto cura il padrone
		local mine = sticker(chest)
		S.fly(mine.p, chest, G.pos(u) + UP * 1, 0.4, 3, function()
			if u.alive then
				G.heal(u, 10, me)
				S.say(u.model or G.pos(u), "CEROTTINO!", WHITE, 0.7)
			end
			S.fade(mine.p, 0.6)
		end, 1)
		S.fade(mine.dot, 0.3)
		-- gli altri tre sul nemico
		S.warn(P, 3, 0.8, c)
		local stuck = {}
		for i = 1, 3 do
			G.after(0.25 + (i - 1) * 0.25, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local s = sticker(chest)
				local to = P + UP * (1.5 + i * 0.6)
				S.fly(s.p, chest, to, 0.55, 3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", to + UP * 3, { tx = "TAC!", c = c, size = 0.8 })
					S.hit(u, P, 3, 2 * k, { knock = 0, slow = 2, fx = item.fx, bag = rec })
					stuck[#stuck + 1] = { s = s, off = Vector3.new(math.cos(i * 2.1), 1 + i * 0.5, math.sin(i * 2.1)) * 0.9 }
				end, 2)
				S.fade(s.dot, 0.5)
			end, "medico cerotto")
		end
		-- restano appiccicati e seguono il nemico
		S.loop(function(dt, t)
			if t > 2.6 then
				return false
			end
			local tp = target.alive and G.pos(target) or P
			for i = 1, #stuck do
				local x = stuck[i]
				if x.s.p.Parent and not x.gone then
					x.s.p.CFrame = CFrame.new(tp + x.off) * CFrame.Angles(0, i, 0.4 * i)
				end
			end
			return S.alive(rec)
		end, 2.7)
		G.after(1.4, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(me.model, "AL TRE...", c, 0.6)
			local tp = target.alive and G.pos(target) or P
			S.warn(S.ground(tp), 3.2, 0.6, c)
			S.fx("line", { c = WHITE, from = me.pos + UP * 3, to = tp, w = 0.15 })
		end, "medico filo")
		G.after(2.05, function()
			if not (S.alive(rec) and u.alive) then
				return
			end
			if me.alive and me.model then
				S.say(me.model, "STRAPPO!", c, 0.6)
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(40), 0, 0), 0.12)
			end
			local tp = target.alive and G.pos(target) or P
			for i = 1, #stuck do
				local x = stuck[i]
				x.gone = true
				if x.s.p.Parent then
					local p0 = x.s.p.Position
					S.fly(x.s.p, p0, me.pos + UP * 3, 0.3, 2, function()
						S.fade(x.s.p, 0.2)
					end, 3)
				end
			end
			S.show("label", tp + UP * 5, { tx = "AHIA!", c = WHITE, size = 1.3 })
			S.show("glyphs", tp + UP * 3, { tx = "*", c = c, n = 4 })
			S.hit(u, S.ground(tp), 3.2, (4 + 2 * #stuck) * k, { knock = 6, up = 22, fx = item.fx, bag = rec })
		end, "medico strappo")
		G.after(2.6, function()
			if me.alive and me.model then
				S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				S.say(me.model, "VISITA FINITA!", WHITE, 0.7)
			end
		end, "medico fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 40,
				pause = 2.8,
				next = G.now() + 0.4,
				fn = function(me, t)
					return care(me, t, rec)
				end,
			}
		end,
	}
end
