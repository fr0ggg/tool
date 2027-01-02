-- OCCHIALI DA SOLE (stella D, potere): oltre alla corazza normale, gli occhiali scendono piano dal cielo
-- e ti si posano sul naso: "COOL.". Finche' li porti, ogni tre secondi e mezzo le lenti fanno un luccichio:
-- un raggio sottile punta il nemico piu' vicino (cerchio d'avviso 0,6 s) e poi diventa un riflesso di sole
-- accecante: chi c'e' dentro barcolla confuso ("ACCECATO!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SUN = Color3.fromRGB(255, 225, 110)

	local function headCF(u)
		local head = u.model and u.model:FindFirstChild("Head")
		if head and head:IsA("BasePart") then
			return head.CFrame * CFrame.new(0, 0.1, -0.62)
		end
		return u.root.CFrame * CFrame.new(0, 1.6, -0.7)
	end

	local function wear(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, SUN)
		local time = math.clamp((item.p and item.p.time) or 10, 5, 10)
		local glasses = S.model(item, { height = 0.55 })
		local drop = 4
		S.loop(function(dt, t)
			if not (glasses.Parent and u.alive and u.root) or t > time then
				S.remove(glasses)
				return false
			end
			S.place(glasses, headCF(u) * CFrame.new(0, drop, 0))
			return true
		end, time + 0.2)
		-- gesto lento: scendono in 0,9 s
		S.anim(0.9, function(a)
			drop = 4 * (1 - S.ease.inOut(a))
		end, function()
			if u.alive then
				S.say(u.model, "COOL.", SUN, 1)
				S.show("sparkle", u, { c = SUN, n = 10 })
			end
		end)

		-- luccichii: avviso col raggio sottile, poi il riflesso
		for i = 1, 3 do
			local t0 = 1.2 + (i - 1) * 3.5
			S.seq({
				{ t0, function()
					if not (u.alive and u.root and glasses.Parent) then
						return
					end
					local e = S.enemy(u, 35)
					if not e then
						return
					end
					local lock = S.ground(G.pos(e))
					local from = headCF(u).Position
					S.fx("line", { from = from, to = lock + UP * 2, c = SUN, w = 0.15 })
					S.warn(lock, 4, 0.6, c)
					S.show("sparkle", glasses, { c = Color3.new(1, 1, 1), n = 4 })
					G.after(0.6, function()
						if not (u.alive and u.root and glasses.Parent) then
							return
						end
						S.fx("line", { from = headCF(u).Position, to = lock + UP * 2, c = SUN, w = 1.4, big = true })
						S.flash(lock + UP, SUN, 5)
						local _, list = S.hit(u, lock, 4, 8 * k, { knock = 10, fx = item.fx, bag = bag })
						for j = 1, #list do
							S.status(list[j].u, "confuse", 1.5, 1, u)
							S.show("label", list[j].u, { tx = "ACCECATO!", c = SUN })
							S.show("flash", list[j].u, { c = SUN, r = 6 })
						end
					end)
				end },
			})
		end
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			wear(ps, item)
		end,
	}
end
