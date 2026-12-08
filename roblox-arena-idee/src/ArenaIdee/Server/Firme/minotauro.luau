-- MINOTAURO (stella C): raspa per terra sbuffando ("SBUFF! SBUFF!") e attorno al nemico si accende un
-- cerchio: dal terreno salgono tre muri di pietra da LABIRINTO che lo chiudono come in un vicolo cieco,
-- con l'unica uscita verso il minotauro. La corsia si segna, il minotauro carica a testa bassa dentro
-- il vicolo e chiude con un colpo d'ascia. Poi i muri si sbriciolano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(150, 140, 120)
	local DUST = Color3.fromRGB(180, 160, 130)

	local function maze(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, STONE)
		S.hold(me, 3)
		local tp = S.ground(G.pos(t))
		local dir = G.flatDir(me.pos, tp)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		me.facing = dir
		S.say(model, "SBUFF! SBUFF!", Color3.new(1, 1, 1), 0.8)
		S.pose(model, "Head", CFrame.Angles(math.rad(25), 0, 0), 0.3)
		for i = 0, 1 do
			G.after(i * 0.3, function()
				if me.alive then
					S.fx("thud", { pos = S.ground(me.pos - dir), r = 1.5 })
					S.fx("poof", { pos = S.ground(me.pos - dir * 1.5), r = 1.5, c = DUST })
				end
			end, "raspa")
		end
		S.warn(tp, 4, 0.8, c)
		-- tre muri: dietro e ai lati del nemico (l'uscita guarda il minotauro)
		local walls = {}
		local specs = { { tp + dir * 3, dir }, { tp + side * 3, side }, { tp - side * 3, side } }
		S.seq({
			{ 0.8, function()
				if not S.alive(rec) then
					return
				end
				for i = 1, 3 do
					local p, n = specs[i][1], specs[i][2]
					local w = S.part({ size = Vector3.new(6.5, 4.5, 1), color = STONE, mat = "Cobblestone", life = 3.5 })
					walls[i] = w
					local g = S.ground(p)
					S.anim(0.3, function(a)
						if w.Parent then
							w.CFrame = CFrame.lookAt(g + UP * (4.5 * a - 2.25), g + UP * (4.5 * a - 2.25) + n)
						end
					end)
				end
				S.shake(tp, 1)
				if t.alive and (G.pos(t) - tp).Magnitude < 5 then
					S.status(t, "glue", 1.3, 1, me)
					S.show("label", t, { tx = "VICOLO CIECO!", c = c })
				end
				-- la corsia della carica
				for i = 1, 3 do
					S.warn(S.ground(me.pos:Lerp(tp, i / 3)), 2.5, 0.6, c)
				end
			end },
			{ 1.4, function()
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.say(model, "MUUUARGH!", Color3.fromRGB(255, 200, 150), 0.8)
				S.fx("dash", { model = model, c = DUST })
				local from = me.pos
				local goal = S.ground(tp - dir * 1.5)
				local prev = from
				local seen = {}
				S.anim(0.4, function(a)
					if me.alive then
						local p = S.ground(from:Lerp(goal, a))
						me.pos = p
						me.facing = dir
						S.sweep(me, prev + UP, p + UP, 2.2, 8 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
						prev = p
					end
				end, function()
					if not (me.alive and model.Parent and S.alive(rec)) then
						return
					end
					S.pose(model, "ArmR", CFrame.Angles(math.rad(-120), 0, 0), 0.1)
					S.fx("swing", { model = model, c = c, arc = 160, reach = 5 })
					S.hit(me, tp + UP * 1.5, 4, 9 * k, { knock = 55, stun = 0.8, fx = item.fx, bag = rec })
					S.show("label", tp + UP * 4, { tx = "CRAC!", c = c })
					G.after(0.3, function()
						if model.Parent then
							S.pose(model, "ArmR", CFrame.new(), 0.2)
							S.pose(model, "Head", CFrame.new(), 0.2)
						end
					end, "ascia")
				end)
			end },
			{ 2.4, function()
				for i = 1, #walls do
					if walls[i].Parent then
						S.show("props", walls[i].Position, { mode = "cube", c = STONE, n = 6, size = 0.7 })
						S.fade(walls[i], 0.4)
					end
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 28,
				pause = 2.8,
				fn = function(me, t)
					return maze(me, t, rec)
				end,
			}
		end,
	}
end
