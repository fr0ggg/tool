-- VAGONCINO DELLE MONTAGNE RUSSE (stella H, cavalcatura): carica come sempre. Ogni tanto si ferma e grida
-- "TENETEVI FORTE!": attorno al nemico si monta da solo, pezzo dopo pezzo, un anello di binari in piedi
-- (il cerchio sotto di lui e' l'avviso). Un vagoncino in miniatura ci sfreccia dentro facendo due giri
-- della morte attorno a lui, "WHEEE!": a ogni passaggio in basso lo travolge, e alla fine gli gira la testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAIL = Color3.fromRGB(200, 205, 215)
	local PINK = Color3.fromRGB(255, 90, 180)

	local function ring(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, PINK)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local R = 4.5 * sz
		S.hold(me, 2.8)
		S.say(model, "TENETEVI FORTE!", item.colors[1] or c, 0.9)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		local C = P + UP * (R + 1.5)
		local segs = {}
		local N = 10
		S.seq({
			{ 0.2, function()
				if t.alive then
					P = S.ground(G.pos(t))
					C = P + UP * (R + 1.5)
				end
				S.warn(P, 3.5 * sz, 1.0, c)
				-- l'anello di binari si monta un pezzo alla volta
				for i = 1, N do
					G.after(i * 0.04, function()
						if not S.alive(rec) then
							return
						end
						local th = (i - 0.5) / N * math.pi * 2 - math.pi / 2
						local p = C + d * (math.cos(th) * R) + UP * (math.sin(th) * R)
						local tan = -d * math.sin(th) + UP * math.cos(th)
						segs[i] = S.part({ size = Vector3.new(1.8, 0.3, R * 0.68), color = (i % 2 == 0) and RAIL or (item.colors[2] or c), mat = "Metal", life = 2.6,
							cf = CFrame.lookAt(p, p + tan, (C - p).Unit) })
					end, "binari")
				end
				S.show("label", C + UP * (R + 1.5), { tx = "CLAC CLAC CLAC", c = RAIL, size = 0.6 })
			end },
			{ 1.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local car = S.prop("train", "rollercar", { item.colors[1] or Color3.fromRGB(220, 40, 40), item.colors[2] or Color3.fromRGB(255, 210, 40) }, 1.8 * sz)
				S.remove(car, 1.6)
				S.say(car, "WHEEE!", c, 1)
				local seen = { {}, {} }
				local prev = C - UP * R
				S.anim(1.1, function(a)
					if not (car.Parent and me.alive) then
						return
					end
					local th = -math.pi / 2 + a * math.pi * 4
					local p = C + d * (math.cos(th) * R) + UP * (math.sin(th) * R)
					local tan = -d * math.sin(th) + UP * math.cos(th)
					S.place(car, CFrame.lookAt(p, p + tan, (C - p).Unit))
					local lap = (a < 0.5) and 1 or 2
					if p.Y < C.Y - R * 0.6 then
						S.sweep(me, prev, p, 2.2 * sz, 4 * k, { knock = 6, up = 6, fx = item.fx, bag = rec }, seen[lap])
					end
					prev = p
				end, function()
					if not car.Parent then
						return
					end
					-- uscita: il vagoncino schizza via in avanti
					local p0 = C - UP * R
					S.fly(car, p0, S.ground(p0 + d * 12) + UP, 0.35, 3, function()
						S.fx("poof", { pos = car:GetPivot().Position, r = 2, c = c })
						car:Destroy()
					end)
					local _, list = S.hit(me, P, 3.5 * sz, 1, { knock = 10, fx = item.fx, bag = rec })
					for j = 1, #(list or {}) do
						S.status(list[j].u, "confuse", 1.6, 1, me)
						S.show("glyphs", list[j].u, { tx = "@", c = c, mode = "spin", dur = 1.2 })
						S.show("bubble", list[j].u, { tx = "ANCORA UN GIRO?!", c = c })
					end
				end)
			end },
			{ 2.4, function()
				for i = 1, N do
					if segs[i] then
						S.fade(segs[i], 0.3)
					end
				end
				if me.alive and model.Parent then
					S.show("confetti", P + UP * 4, { c = c, c2 = RAIL, n = 10 })
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.8,
				next = G.now() + 0.5,
				fn = function(me, t)
					return ring(me, t, rec)
				end,
			}
		end,
	}
end
