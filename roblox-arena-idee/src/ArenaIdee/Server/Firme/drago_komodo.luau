-- DRAGO DI KOMODO (stella G, evocazione): il varano morde col veleno come sempre. Ogni tanto si ferma,
-- tira fuori la lingua biforcuta e assaggia l'aria ("SSST... SSST..."): davanti a lui si accende il cerchio
-- verde, poi uno scatto e un morso secco "CRAC!". Sopra chi e' stato morso compare una clessidra verde e
-- il varano non ha fretta: sbadiglia "...ASPETTO". Quando la sabbia finisce il veleno scoppia in una
-- nuvola verde dove si trova il morso (nuovo cerchio d'avviso): fa male anche a chi e' vicino e rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TONGUE = Color3.fromRGB(235, 120, 150)
	local VENOM = Color3.fromRGB(120, 230, 60)
	local SAND = Color3.fromRGB(235, 200, 110)

	local function hourglass(me, t, rec, k, c)
		local item = rec.item
		local top = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.35, life = 2.4 })
		local bot = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = c, mat = "Glass", transp = 0.35, life = 2.4 })
		local sand = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = SAND, mat = "Sand", life = 2.4 })
		S.show("count", t, { n = 2, tx = "EFFETTO!", c = c })
		S.loop(function(dt, tt)
			if not (t.alive and top.Parent) then
				return false
			end
			local p = G.pos(t) + UP * ((t.height or 5) + 1.5)
			top.CFrame = CFrame.new(p + UP * 0.5)
			bot.CFrame = CFrame.new(p - UP * 0.5)
			local a = math.min(1, tt / 2)
			sand.Size = Vector3.new(0.6, 0.05 + 0.5 * a, 0.6)
			sand.CFrame = CFrame.new(p - UP * (0.95 - sand.Size.Y / 2))
			return tt < 2.3
		end, 2.5)
		local spot
		G.after(1.4, function()
			if not (t.alive and S.alive(rec)) then
				return
			end
			spot = S.ground(G.pos(t))
			S.warn(spot, 5, 0.6, c)
		end, "komodo avviso")
		G.after(2.05, function()
			S.remove(top)
			S.remove(bot)
			S.remove(sand)
			if not (spot and me.alive and S.alive(rec)) then
				return
			end
			S.fx("cloud", { c = c, pos = spot, r = 5, time = 1 })
			S.show("label", spot + UP * 5, { tx = "EFFETTO!", c = c, size = 1.1 })
			S.hit(me, spot, 5, 8 * k, { knock = 10, slow = 2, fx = item.fx, bag = rec })
		end, "komodo veleno")
	end

	local function taste(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, VENOM)
		local h = math.clamp(me.height or 2, 1.5, 5)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		S.hold(me, 3)
		S.say(model, "SSST... SSST...", c, 0.8)
		-- la lingua biforcuta: esce e rientra tre volte
		local stem = S.part({ size = Vector3.new(0.18, 0.1, 1), color = TONGUE, life = 1 })
		local forkL = S.part({ size = Vector3.new(0.12, 0.08, 0.6), color = TONGUE, life = 1 })
		local forkR = S.part({ size = Vector3.new(0.12, 0.08, 0.6), color = TONGUE, life = 1 })
		S.anim(0.85, function(a)
			if not (stem.Parent and me.alive) then
				return
			end
			local d = me.facing or dir
			local len = 0.3 + 1.6 * math.abs(math.sin(a * math.pi * 3))
			local mouth = S.face(me.pos + d * (h * 0.8) + UP * (h * 0.3), d)
			stem.Size = Vector3.new(0.18, 0.1, len)
			stem.CFrame = mouth * CFrame.new(0, 0, -len / 2)
			forkL.CFrame = mouth * CFrame.new(0, 0, -len) * CFrame.Angles(0, math.rad(25), 0) * CFrame.new(0, 0, -0.3)
			forkR.CFrame = mouth * CFrame.new(0, 0, -len) * CFrame.Angles(0, math.rad(-25), 0) * CFrame.new(0, 0, -0.3)
		end, function()
			S.remove(stem)
			S.remove(forkL)
			S.remove(forkR)
		end)
		-- la mira si blocca quando appare il cerchio
		local spot = S.ground(G.pos(t))
		S.warn(spot, 4, 0.7, c)
		S.pose(model, "Tail", CFrame.Angles(0, math.rad(30), 0), 0.3)
		G.after(0.75, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			local from = me.pos
			local goal = S.ground(spot - dir * 2)
			S.anim(0.18, function(a)
				if me.alive then
					me.pos = S.ground(from:Lerp(goal, a))
					me.facing = dir
				end
			end, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("bite", { model = model, pos = spot + UP * 2 })
				S.show("label", spot + UP * 4, { tx = "CRAC!", c = c })
				local _, list = S.hit(me, spot, 4, 6 * k, { knock = 15, fx = item.fx, bag = rec })
				for i = 1, math.min(2, #(list or {})) do
					hourglass(me, list[i].u, rec, k, c)
				end
				S.pose(model, "Tail", CFrame.Angles(0, math.rad(-20), 0), 0.6)
				G.after(0.5, function()
					S.say(model, "...ASPETTO", SAND, 1)
				end, "komodo sbadiglio")
			end)
		end, "komodo scatto")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 16,
				pause = 3,
				fn = function(me, t)
					return taste(me, t, rec)
				end,
			}
		end,
	}
end
