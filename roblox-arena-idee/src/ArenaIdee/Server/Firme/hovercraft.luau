-- HOVERCRAFT (stella F, cavalcatura): carica come sempre. Ogni tanto punta un nemico e gli gira attorno
-- in derapata ("VRRRIIII!"), lasciando a terra un anello di spruzzi che si chiude intorno a lui (il
-- cerchio al centro avvisa). Quando il giro e' completo il cuscino d'aria si sgonfia di colpo
-- ("PFFFSH!"): il vortice al centro solleva chi c'e' dentro e lo fa ricadere stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPRAY = Color3.fromRGB(200, 235, 255)
	local ORANGE = Color3.fromRGB(255, 140, 40)

	local function drift(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, SPRAY)
		local co = item.colors[3] or ORANGE
		S.hold(me, 2.6)
		local C = S.ground(G.pos(t))
		local off = Vector3.new(me.pos.X - C.X, 0, me.pos.Z - C.Z)
		local R = math.clamp(off.Magnitude, 7, 11)
		local a0 = off.Magnitude > 0.1 and math.atan2(off.Z, off.X) or 0
		local IN = 5.5 * math.clamp(item.size or 1, 0.8, 1.4)
		S.warn(C, IN, 1.5, c)
		S.say(model, "VRRRIIII!", co, 1)
		S.show("smoke", me, { c = SPRAY, n = 6 })
		local dropped = 0
		S.anim(1.4, function(a)
			if not me.alive then
				return
			end
			local ang = a0 + a * math.pi * 2
			local p = C + Vector3.new(math.cos(ang), 0, math.sin(ang)) * R
			me.pos = S.ground(p)
			me.facing = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			-- l'anello di spruzzi che si chiude
			if a * 12 >= dropped + 1 and dropped < 12 then
				dropped = dropped + 1
				local wcf = S.face(me.pos, me.facing)
				local w = S.part({ size = Vector3.new(1.4, 0.4, 3), cf = wcf, color = c, mat = "Glass", transp = 0.35, life = 2 })
				S.anim(1.6, function(b)
					if w.Parent then
						local hh = math.sin(math.min(1, b * 2) * math.pi * 0.5) * 2.5
						w.Size = Vector3.new(1.4, 0.4 + hh, 3)
						w.CFrame = wcf * CFrame.new(0, hh / 2, 0)
						w.Transparency = 0.35 + b * 0.6
					end
				end)
			end
		end, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.show("label", C + UP * 6, { tx = "PFFFSH!", c = co })
			S.fx("vortex", { c = c, pos = C, r = IN, time = 0.8 })
			S.show("ring", C, { c = SPRAY, r = IN, n = 2 })
			local _, list = S.hit(me, C, IN, 9 * k, { knock = 6, up = 45, stun = 0.8, fx = item.fx, bag = rec })
			for i = 1, #list do
				S.say(list[i].u.model, "GIRA TUTTO!", SPRAY, 0.8)
			end
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2,
				next = G.now() + 0.8,
				fn = function(me, t)
					return drift(me, t, rec)
				end,
			}
		end,
	}
end
