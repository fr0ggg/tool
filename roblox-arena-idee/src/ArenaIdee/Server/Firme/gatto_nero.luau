-- GATTO NERO (stella D, creatura): ogni tanto il gatto nero taglia la strada al nemico: corre di traverso
-- davanti a lui lasciando impronte scure (percorso e cerchio d'avviso). Chi e' li' ha SFORTUNA: un "13"
-- gli gira sopra la testa, scivola, e da una corda in cielo si stacca un'incudine (secondo cerchio
-- d'avviso): "BONK!". Il gatto si siede, alza la zampa e se la lecca soddisfatto: "MIAO."
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LUCK = Color3.fromRGB(150, 80, 220)
	local IRON = Color3.fromRGB(90, 90, 100)

	local function anvil(me, rec, lp, k)
		S.warn(lp, 3.5, 0.8, LUCK)
		local rope = S.part({ size = Vector3.new(0.12, 10, 0.12), cf = CFrame.new(lp + UP * 23), color = Color3.fromRGB(200, 180, 140), life = 1 })
		local box = S.prop("weight", "anvil", { IRON, IRON, IRON }, 1.8)
		S.place(box, CFrame.new(lp + UP * 17))
		S.seq({
			{ 0.45, function()
				S.say(lp + UP * 18, "TAC!", Color3.new(1, 1, 1), 0.4)
				S.remove(rope)
				S.anim(0.35, function(a)
					if box.Parent then
						S.place(box, CFrame.new(lp + UP * (17 * (1 - a * a))))
					end
				end, function()
					S.fade(box, 0.6)
					S.fx("thud", { pos = lp, r = 3 })
					S.shake(lp, 1)
					if me.alive and S.alive(rec) then
						S.show("label", lp + UP * 4, { tx = "BONK!", c = LUCK })
						S.hit(me, lp, 3.5, 10 * k, { knock = 10, stun = 0.6, fx = rec.item.fx, bag = rec })
					end
				end)
			end },
		})
	end

	local function cross(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive) then
			return false
		end
		me.busy = true
		S.hold(me, 2.6)
		local k = S.mul(rec.item)
		local tp = S.ground(G.pos(t))
		local f = G.flatDir(me.pos, tp)
		local side = Vector3.new(-f.Z, 0, f.X)
		local a0 = S.ground(tp - f * 2 + side * 7)
		local b0 = S.ground(tp - f * 2 - side * 7)
		S.fx("line", { from = a0 + UP * 0.2, to = b0 + UP * 0.2, c = LUCK, w = 1 })
		S.warn(tp, 4, 0.8, LUCK)
		local start = me.pos
		S.anim(0.25, function(a)
			if me.alive then
				me.pos = start:Lerp(a0, a)
			end
		end)
		S.seq({
			{ 0.3, function()
				if not me.alive then
					return
				end
				me.facing = -side
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = a0:Lerp(b0, a)
						me.facing = -side
					end
				end)
				for i = 1, 4 do
					local p = a0:Lerp(b0, i / 5) + UP * 0.08
					S.fade(S.part({ size = Vector3.new(0.7, 0.06, 0.7), cf = CFrame.new(p), color = Color3.fromRGB(20, 15, 25), life = 2.5 }), 2.4)
				end
			end },
			{ 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local _, list = S.hit(me, tp, 4, 4 * k, { knock = 0, stun = 0.7, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					S.show("label", o, { tx = "SFORTUNA!", c = LUCK })
					S.show("glyphs", o, { tx = "13", c = LUCK, mode = "spin", dur = 1.5 })
					G.knock(o, UP * 22 - side * 12)
				end
				local victim = list[1] and list[1].u
				anvil(me, rec, S.ground(victim and G.pos(victim) or tp), k)
			end },
			{ 1.8, function()
				if not (me.alive and model.Parent) then
					return
				end
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-80), 0, 0), 0.2)
				S.pose(model, "Tail", CFrame.Angles(math.rad(-40), 0, 0), 0.3)
				me.hover = -0.3
				S.say(model, "MIAO.", LUCK, 1)
			end },
			{ 2.6, function()
				me.busy = nil
				me.hover = 0
				if model.Parent then
					S.pose(model, "LegFR", CFrame.new(), 0.2)
					S.pose(model, "Tail", CFrame.new(), 0.2)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.6,
				next = G.now() + 1,
				fn = function(me, t)
					return cross(me, t, rec)
				end,
			}
		end,
	}
end
