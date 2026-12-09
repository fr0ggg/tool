-- BEFANA (stella C): vola e lancia come sempre, ma ogni tanto fa la sua mossa della CALZA. Grida
-- "CHI E' STATO CATTIVO?" e sopra il nemico appare una calza gigante a righe che dondola e si riempie
-- (barra "CARBONE"), mentre a terra si accendono tre cerchi scuri. La calza si capovolge: cadono tre
-- pezzi di carbone fumanti (botta e rallentati). Dal fondo della calza escono pero' due caramelle che
-- volano dal suo padrone e lo curano un poco: "GNAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local COAL = Color3.fromRGB(30, 30, 32)
	local CANDY = { Color3.fromRGB(255, 120, 200), Color3.fromRGB(120, 230, 255) }

	local function stocking(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local owner = S.owner(rec)
		local c = G.fxColor(item.fx, Color3.fromRGB(120, 60, 160))
		S.hold(me, 2.4)
		S.say(model, "CHI E' STATO CATTIVO?", item.colors[3] or RED, 1.2)
		local tp = S.ground(G.pos(t))
		local top = tp + UP * 10
		-- la calza: gamba, fascia bianca, piede
		local leg = S.part({ size = Vector3.new(2.2, 4, 2.2), color = RED, mat = "Fabric", life = 3 })
		local cuff = S.part({ size = Vector3.new(2.6, 1, 2.6), color = WHITE, mat = "Fabric", life = 3 })
		local foot = S.part({ size = Vector3.new(2.2, 1.8, 3.4), color = RED, mat = "Fabric", life = 3 })
		local tilt = 0
		local function place(sw)
			local cf = CFrame.new(top) * CFrame.Angles(sw, 0, tilt)
			cuff.CFrame = cf * CFrame.new(0, 2.4, 0)
			leg.CFrame = cf
			foot.CFrame = cf * CFrame.new(0, -2.5, -0.7)
		end
		local t0 = G.now()
		S.anim(1.6, function(a)
			if leg.Parent then
				place(math.sin((G.now() - t0) * 6) * 0.25)
			end
		end)
		S.show("meter", leg, { tx = "CARBONE", c = COAL, c2 = c, dur = 0.8 })
		local spots = {}
		for i = 1, 3 do
			local ang = i * 2.1
			spots[i] = S.ground(tp + Vector3.new(math.cos(ang), 0, math.sin(ang)) * (i == 1 and 0 or 2.5))
			S.warn(spots[i], 3, 0.9, c)
		end
		S.seq({
			-- si capovolge: cade il carbone
			{ 0.6, function()
				S.anim(0.3, function(a)
					tilt = a * math.pi
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				for i = 1, 3 do
					local lump = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.2), color = COAL, mat = "Slate", life = 1.5 })
					S.fly(lump, top + UP * 1.5, spots[i] + UP * 0.5, 0.25 + i * 0.05, 0, function()
						S.remove(lump)
						if not (me.alive and S.alive(rec)) then
							return
						end
						S.hit(me, spots[i], 3, 5 * k, { knock = 15, slow = 1.5, fx = item.fx, bag = rec })
						S.show("smoke", spots[i], { c = COAL, n = 4 })
					end, 2)
				end
				S.show("label", tp + UP * 5, { tx = "CARBONE!", c = COAL })
			end },
			-- le caramelle per il padrone
			{ 1.4, function()
				if not (S.alive(rec) and owner and owner.alive) then
					return
				end
				for i = 1, 2 do
					local candy = S.prop("food_dish", "candy", { CANDY[i], WHITE }, 1)
					S.remove(candy, 2)
					S.fly(candy, top, G.pos(owner) + UP * 2, 0.7 + i * 0.15, 6, function()
						if candy.Parent then
							S.remove(candy)
						end
						if owner.alive then
							G.heal(owner, 5 * k, owner)
							S.fx("heal", { amt = 5 * k, pos = G.pos(owner) + UP * 2 })
							S.say(owner.model, "GNAM!", CANDY[i], 0.6)
						end
					end, 2)
				end
			end },
			{ 1.8, function()
				if leg.Parent then
					S.fx("poof", { pos = top, r = 3, c = WHITE })
					S.fade(leg, 0.4)
					S.fade(cuff, 0.4)
					S.fade(foot, 0.4)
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
				pause = 2.2,
				fn = function(me, t)
					return stocking(me, t, rec)
				end,
			}
		end,
	}
end
